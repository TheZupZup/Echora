import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:dbus/dbus.dart';

import '../../app_info.dart';
import '../../native/api/mpris.dart';
import 'desktop_notifier.dart';

/// Which of the two D-Bus ways to show a notification is being used.
enum NotificationTransport {
  /// `org.freedesktop.portal.Notification` on the desktop portal. Tried first
  /// because it is the only route a Flatpak has: the sandbox may not talk to
  /// an arbitrary bus name, and Linthra deliberately asks for no
  /// `--talk-name` (see docs/audits/flatpak-permissions.md).
  portal,

  /// `org.freedesktop.Notifications`, the freedesktop spec interface every
  /// notification daemon implements. The route on a host with no portal (a
  /// bare window manager with `dunst`, say), where the session bus is
  /// directly reachable.
  freedesktop,
}

/// What one attempt at one route came to.
///
/// A refusal and a silence are handled differently: a refusal means "ask the
/// other route", a silence means the connection is carrying a call that will
/// never come back and has to be given up.
enum _SendOutcome { delivered, refused, timedOut }

/// Shows Linux desktop notifications over D-Bus.
///
/// D-Bus is what a desktop notification *is*: a method call to the session's
/// notification service. Linthra already speaks it for MPRIS through the same
/// package, so this needs no new dependency, no native code, and, the part
/// that matters, no subprocess. Shelling out to `notify-send` would mean
/// spawning a binary found on `PATH` with strings built from track metadata,
/// from a music player, which is a worse idea than it first looks and is not
/// available inside the Flatpak anyway.
///
/// **Two routes, portal first.** The portal is what the sandbox can reach, and
/// asking for it costs no permission at all; the spec interface is the
/// fallback for a host that has no portal running. Whichever answers is
/// remembered, so the common case is one call per notification. Both are
/// best-effort: a refusal, a missing service or a bus that went away is
/// swallowed and the notifier simply re-probes next time.
///
/// **One notification, replaced.** The portal route reuses a fixed id and the
/// spec route passes the previous notification's id as `replaces_id`, so a
/// listener moving through an album ends up with one "now playing" entry that
/// updates, not a stack of them in the shell's tray.
///
/// **Artwork, when the route supports it safely.** The spec interface takes an
/// `image-path` hint, which is a local file the daemon opens itself. The
/// portal takes a serialized icon, and only accepted the `bytes` form from
/// version 2 of its interface, so the cover is attached there only when the
/// running portal says it is that new, and then as bytes read from Linthra's
/// own cache, bounded at 512 KiB (`MAX_IMAGE_BYTES` in the Rust core: a
/// megabyte of image per track change does not belong on the session bus),
/// rather than as a path the sandbox and the host would disagree about.
class DBusDesktopNotifier implements DesktopNotifier {
  DBusDesktopNotifier({
    DBusClient Function() clientFactory = DBusClient.session,
    Future<Uint8List?> Function(Uri image)? readImage,
    this.callDeadline = defaultCallDeadline,
  })  : _clientFactory = clientFactory,
        _readImage = readImage ?? _readImageFile;

  /// The installed desktop entry, minus its `.desktop` suffix. Also the name
  /// of the installed hicolor icon, which is what makes a daemon draw
  /// Linthra's icon beside the notification. Must stay the app id
  /// `linux/packaging/<app id>.desktop` is installed under, like
  /// `MprisPlayerObject.desktopEntry`.
  static const String desktopEntry = 'io.github.thezupzup.linthra';

  /// The id every "now playing" notification is filed under on the portal
  /// route. Fixed on purpose: the portal replaces a notification that reuses
  /// an id, which is exactly the behaviour wanted here.
  static const String notificationId = 'now-playing';

  /// How long the spec route asks the daemon to keep the notification up.
  ///
  /// Only a request: every daemon is free to ignore it, and several do. Long
  /// enough to read a title and an artist, short enough that it is gone before
  /// the next track.
  static const Duration expireAfter = Duration(seconds: 5);

  /// How long one notification may take before it is given up on.
  ///
  /// A notification service is local and answers in milliseconds, so a call
  /// still outstanding after this was never coming back. `Future.timeout`
  /// only ends the *wait*, though, not the D-Bus call underneath it: that call
  /// stays outstanding, and could still land a stale notification later. So a
  /// timeout also drops the connection (see [_discardClient]), which is what
  /// actually abandons the call, and leaves the rest to the next track change
  /// rather than piling a second call onto a service that is not answering.
  static const Duration defaultCallDeadline = Duration(seconds: 5);

  static const String _portalDestination = 'org.freedesktop.portal.Desktop';
  static const String _portalInterface = 'org.freedesktop.portal.Notification';
  static const String _propertiesInterface = 'org.freedesktop.DBus.Properties';
  static const String _freedesktopName = 'org.freedesktop.Notifications';

  /// The deadline for one notification. Injectable so a test can assert the
  /// bound without waiting for it.
  final Duration callDeadline;

  final DBusClient Function() _clientFactory;
  final Future<Uint8List?> Function(Uri image) _readImage;

  DBusClient? _client;
  bool _disposed = false;

  /// The route that last worked, or null while it is still unknown (or has
  /// just stopped working).
  /// Which route worked last, the portal's version and the id each new
  /// notification replaces, kept in the Rust core (`Delivery` in
  /// native/linthra_core/src/desktop_notify.rs).
  final NotificationDelivery _delivery = NotificationDelivery();

  NotificationTransport? get transport => switch (_delivery.transport()) {
        null => null,
        NotificationRoute.portal => NotificationTransport.portal,
        NotificationRoute.freedesktop => NotificationTransport.freedesktop,
      };

  @override
  bool get isSupported => true;

  @override
  Future<void> show(DesktopNotification notification) async {
    if (_disposed) return;
    final DBusClient? client = _connect();
    if (client == null) return;

    for (final NotificationRoute route in _delivery.routes()) {
      final _SendOutcome outcome = await _send(client, route, notification);
      final bool tryNext = _delivery.attempted(
        route: route,
        outcome: switch (outcome) {
          _SendOutcome.delivered => NotificationOutcome.delivered,
          _SendOutcome.refused => NotificationOutcome.refused,
          _SendOutcome.timedOut => NotificationOutcome.timedOut,
        },
      );
      if (outcome == _SendOutcome.timedOut) {
        // A call that never answers means a wedged bus, not a refusal:
        // start over on a fresh connection next time.
        await _discardClient();
      }
      if (!tryNext) return;
    }
    // Nothing answered. Forget the route rather than pinning one that is not
    // there, so a daemon that shows up later is found on the next track.
    _delivery.exhausted();
  }

  /// The bus connection, opened on first use.
  ///
  /// Lazy so a listener who never turns notifications on never opens one, and
  /// guarded so a host with no session bus is "no notifications" rather than a
  /// thrown error. `DBusClient` connects on its first call, not here.
  DBusClient? _connect() {
    if (_client != null) return _client;
    try {
      return _client = _clientFactory();
    } catch (_) {
      return null;
    }
  }

  Future<_SendOutcome> _send(
    DBusClient client,
    NotificationRoute route,
    DesktopNotification notification,
  ) async {
    try {
      final bool delivered;
      switch (route) {
        case NotificationRoute.portal:
          delivered =
              await _sendPortal(client, notification).timeout(callDeadline);
        case NotificationRoute.freedesktop:
          delivered = await _sendFreedesktop(client, notification)
              .timeout(callDeadline);
      }
      return delivered ? _SendOutcome.delivered : _SendOutcome.refused;
    } on TimeoutException {
      return _SendOutcome.timedOut;
    } catch (_) {
      // A service that is not on the bus, or one that refused the call: try
      // the other route, never an error the caller has to handle.
      return _SendOutcome.refused;
    }
  }

  /// Closes and forgets the bus connection, so the next notification opens a
  /// fresh one.
  ///
  /// What abandons a call that timed out: closing the connection takes the
  /// outstanding call with it. The notification id is kept on purpose, since
  /// it belongs to the daemon's id space rather than to this connection, so a
  /// reconnect still replaces the notification already on screen.
  Future<void> _discardClient() async {
    final DBusClient? client = _client;
    _client = null;
    if (client == null) return;
    try {
      await client.close();
    } catch (_) {
      // Best-effort: a connection being thrown away cannot fail usefully.
    }
  }

  Future<bool> _sendPortal(
    DBusClient client,
    DesktopNotification notification,
  ) async {
    final PortalTakes takes = NotificationDelivery.portalTakes(
      version: await _readPortalVersion(client),
    );
    // No readable version means no portal to talk to.
    if (!takes.notification) return false;

    final Map<String, DBusValue> body = <String, DBusValue>{
      'title': DBusString(notification.title),
      if (notification.body.isNotEmpty) 'body': DBusString(notification.body),
      // A now-playing toast is never urgent; "low" is what keeps it out of a
      // do-not-disturb break-through on the desktops that honour priorities.
      'priority': const DBusString('low'),
    };
    if (takes.icon) {
      final Uint8List? bytes = await _imageBytes(notification.image);
      if (bytes != null) {
        // The `g_icon_serialize` form for a GBytesIcon: ('bytes', <ay>).
        body['icon'] = DBusStruct(<DBusValue>[
          const DBusString('bytes'),
          DBusVariant(DBusArray.byte(bytes)),
        ]);
      }
    }

    await client.callMethod(
      destination: _portalDestination,
      path: DBusObjectPath('/org/freedesktop/portal/desktop'),
      interface: _portalInterface,
      name: 'AddNotification',
      values: <DBusValue>[
        const DBusString(notificationId),
        DBusDict.stringVariant(body),
      ],
    );
    return true;
  }

  /// The portal's `version` property, or 0 when there is no portal to ask.
  Future<int> _readPortalVersion(DBusClient client) async {
    final int? known = _delivery.portalVersion();
    if (known != null) return known;
    try {
      final DBusMethodSuccessResponse reply = await client.callMethod(
        destination: _portalDestination,
        path: DBusObjectPath('/org/freedesktop/portal/desktop'),
        interface: _propertiesInterface,
        name: 'Get',
        values: <DBusValue>[
          const DBusString(_portalInterface),
          const DBusString('version'),
        ],
      );
      final DBusValue? returned =
          reply.returnValues.isEmpty ? null : reply.returnValues.first;
      final DBusValue? value =
          returned is DBusVariant ? returned.value : returned;
      return _delivery.readPortalVersion(
        version: value is DBusUint32 ? value.value : null,
      );
    } catch (_) {
      // Not kept: a portal that is merely slow or restarting must still get
      // another chance on the next track.
      return _delivery.readPortalVersion();
    }
  }

  Future<bool> _sendFreedesktop(
    DBusClient client,
    DesktopNotification notification,
  ) async {
    final Map<String, DBusValue> hints = <String, DBusValue>{
      // Low urgency, and transient: a track change belongs on screen for a
      // moment, not in the shell's notification history for the evening.
      'urgency': const DBusByte(0),
      'transient': const DBusBoolean(true),
      'desktop-entry': const DBusString(desktopEntry),
    };
    final Uri? image = notification.image;
    if (image != null) hints['image-path'] = DBusString(image.toString());

    final DBusMethodSuccessResponse reply = await client.callMethod(
      destination: _freedesktopName,
      path: DBusObjectPath('/org/freedesktop/Notifications'),
      interface: _freedesktopName,
      name: 'Notify',
      values: <DBusValue>[
        const DBusString(AppInfo.name),
        DBusUint32(_delivery.replacesId()),
        // An icon-theme name, not a path: the same one the installed desktop
        // entry's `Icon=` resolves through.
        const DBusString(desktopEntry),
        DBusString(notification.title),
        DBusString(String.fromCharCodes(notificationBodyMarkup(
          body: Uint16List.fromList(notification.body.codeUnits),
        ))),
        // No actions. A notification with buttons would be a second transport
        // control, and the shell already has the MPRIS one.
        DBusArray.string(const <String>[]),
        DBusDict.stringVariant(hints),
        DBusInt32(expireAfter.inMilliseconds),
      ],
    );
    final DBusValue? id =
        reply.returnValues.isEmpty ? null : reply.returnValues.first;
    _delivery.notified(id: id is DBusUint32 ? id.value : null);
    return true;
  }

  /// The body with the spec's markup characters made literal.
  ///
  /// The freedesktop spec's `body` is markup-capable: a daemon advertising
  /// `body-markup` parses a small HTML-like subset of it, links and formatting
  /// included. A track's artist and album are whatever a tagger or a server
  /// put there, so unescaped an ordinary `&` or `<` in a name makes invalid
  /// markup, which is a subtitle a daemon is free to mangle or drop, and a
  /// server could put formatting or a link in a name and have a desktop
  /// render it. Escaping here keeps the subtitle exactly the text the app
  /// shows.
  ///
  /// Only this route needs it. The portal's `body` is literal text by
  /// contract (markup is a separate `markup-body` key, which Linthra does not
  /// send), so escaping there would put a visible `&amp;` in a song's title.
  /// The spec's `summary` is not markup either and is left alone for the same
  /// reason.
  /// The cover's bytes, or null when there is no cover, it cannot be read, or
  /// it is larger than the Rust core lets through inline.
  Future<Uint8List?> _imageBytes(Uri? image) async {
    if (image == null || !image.isScheme('file')) return null;
    try {
      return await _readImage(image);
    } catch (_) {
      // A cover that has been evicted between being cached and being sent is
      // "no cover", not a failed notification.
      return null;
    }
  }

  static Future<Uint8List?> _readImageFile(Uri image) async {
    final File file = File(image.toFilePath());
    if (!await file.exists()) return null;
    if (!notificationImageFits(size: await file.length())) return null;
    return file.readAsBytes();
  }

  @override
  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    final DBusClient? client = _client;
    _client = null;
    if (client == null) return;
    try {
      await client.close();
    } catch (_) {
      // Closing a client that never connected can throw; teardown is
      // best-effort like every other step at shutdown.
    }
  }
}
