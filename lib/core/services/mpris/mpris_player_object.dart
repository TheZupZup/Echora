import 'dart:async';

import 'package:dbus/dbus.dart';

import '../../app_info.dart';
import '../../models/playback_state.dart';
import '../../models/repeat_mode.dart';
import '../../models/track.dart';
import '../../native/api/mpris.dart';
import '../desktop_application_actions.dart';
import '../media_artwork_source.dart';
import '../playback_controller.dart';
import 'mpris_rust.dart';

/// The D-Bus object every Linux desktop shell talks to: `/org/mpris/MediaPlayer2`.
///
/// MPRIS is how GNOME's lock screen and top-bar controls, KDE's media applet,
/// `playerctl` and the media keys all discover and drive a player. Implementing
/// it is what makes Linthra a real desktop music player rather than a window
/// that happens to make sound.
///
/// Everything here translates between the spec's properties/methods and
/// [PlaybackController]; what each one means is decided in the Rust core
/// (native/linthra_core/src/mpris.rs), which also keeps the track id and the
/// seek bookkeeping. Nothing owns a bus connection, a name, or a subscription
/// ([MprisMediaSession] does), so the whole mapping can be driven and asserted
/// in a unit test with no session bus in sight.
///
/// **What is deliberately not published.** `xesam:url` is part of the spec and
/// is omitted on purpose: for a remote track it is an authenticated stream URL,
/// and for a local one it is the user's file path. Either way it would be
/// readable by every process on the session bus, and no shell needs it to draw
/// a now-playing card. `mpris:artUrl` is filtered the same way the Android media
/// session filters `MediaItem.artUri` - a platform-loadable cover, or the
/// already-cached local copy, never an app-internal reference and never a
/// credentialed URL.
class MprisPlayerObject extends DBusObject {
  MprisPlayerObject(
    this._controller, {
    MediaArtworkSource? artwork,
    DesktopApplicationActions? application,
  })  : _artwork = artwork,
        _application = application,
        super(DBusObjectPath('/org/mpris/MediaPlayer2'));

  static const String rootInterface = 'org.mpris.MediaPlayer2';
  static const String playerInterface = 'org.mpris.MediaPlayer2.Player';

  /// The installed desktop entry, minus its `.desktop` suffix - how a shell
  /// finds Linthra's icon and name. Must stay the app id
  /// `linux/packaging/<app id>.desktop` is installed under.
  static const String desktopEntry = 'io.github.thezupzup.linthra';

  final PlaybackController _controller;
  final MediaArtworkSource? _artwork;

  /// The window and the process behind it, when this build has one it can act
  /// on. Null on a host that cannot raise or quit itself, and then
  /// `CanRaise`/`CanQuit` are false and both methods do nothing, which is what
  /// the spec asks of a player that cannot perform them.
  final DesktopApplicationActions? _application;

  /// The track id (a counter: a valid object path that says nothing about the
  /// library) and the seek bookkeeping, kept in the Rust core.
  final MprisPlayer _player = MprisPlayer();

  PlaybackState get _state => _controller.state;

  // ---------------------------------------------------------------- introspect

  @override
  List<DBusIntrospectInterface> introspect() {
    return <DBusIntrospectInterface>[
      DBusIntrospectInterface(
        rootInterface,
        methods: <DBusIntrospectMethod>[
          DBusIntrospectMethod('Raise'),
          DBusIntrospectMethod('Quit'),
        ],
        properties: <DBusIntrospectProperty>[
          _readable('CanQuit', 'b'),
          _readable('CanRaise', 'b'),
          _readable('HasTrackList', 'b'),
          _readable('Identity', 's'),
          _readable('DesktopEntry', 's'),
          _readable('SupportedUriSchemes', 'as'),
          _readable('SupportedMimeTypes', 'as'),
        ],
      ),
      DBusIntrospectInterface(
        playerInterface,
        methods: <DBusIntrospectMethod>[
          DBusIntrospectMethod('Next'),
          DBusIntrospectMethod('Previous'),
          DBusIntrospectMethod('Pause'),
          DBusIntrospectMethod('PlayPause'),
          DBusIntrospectMethod('Stop'),
          DBusIntrospectMethod('Play'),
          DBusIntrospectMethod('Seek', args: <DBusIntrospectArgument>[
            DBusIntrospectArgument(
                DBusSignature('x'), DBusArgumentDirection.in_,
                name: 'Offset'),
          ]),
          DBusIntrospectMethod('SetPosition', args: <DBusIntrospectArgument>[
            DBusIntrospectArgument(
                DBusSignature('o'), DBusArgumentDirection.in_,
                name: 'TrackId'),
            DBusIntrospectArgument(
                DBusSignature('x'), DBusArgumentDirection.in_,
                name: 'Position'),
          ]),
          DBusIntrospectMethod('OpenUri', args: <DBusIntrospectArgument>[
            DBusIntrospectArgument(
                DBusSignature('s'), DBusArgumentDirection.in_,
                name: 'Uri'),
          ]),
        ],
        signals: <DBusIntrospectSignal>[
          DBusIntrospectSignal('Seeked', args: <DBusIntrospectArgument>[
            DBusIntrospectArgument(
                DBusSignature('x'), DBusArgumentDirection.out,
                name: 'Position'),
          ]),
        ],
        properties: <DBusIntrospectProperty>[
          _readable('PlaybackStatus', 's'),
          DBusIntrospectProperty('LoopStatus', DBusSignature('s'),
              access: DBusPropertyAccess.readwrite),
          _readable('Rate', 'd'),
          DBusIntrospectProperty('Shuffle', DBusSignature('b'),
              access: DBusPropertyAccess.readwrite),
          _readable('Metadata', 'a{sv}'),
          DBusIntrospectProperty('Volume', DBusSignature('d'),
              access: DBusPropertyAccess.readwrite),
          _readable('Position', 'x'),
          _readable('MinimumRate', 'd'),
          _readable('MaximumRate', 'd'),
          _readable('CanGoNext', 'b'),
          _readable('CanGoPrevious', 'b'),
          _readable('CanPlay', 'b'),
          _readable('CanPause', 'b'),
          _readable('CanSeek', 'b'),
          _readable('CanControl', 'b'),
        ],
      ),
    ];
  }

  /// Runs one of the root interface's application actions without waiting for
  /// it. Nothing on this object may block a D-Bus reply, least of all Quit,
  /// whose whole job is to take the connection away.
  void _startApplicationAction(
    Future<void> Function(DesktopApplicationActions actions) action,
  ) {
    final DesktopApplicationActions? actions = _application;
    if (actions == null) return;
    unawaited(action(actions));
  }

  static DBusIntrospectProperty _readable(String name, String signature) =>
      DBusIntrospectProperty(name, DBusSignature(signature),
          access: DBusPropertyAccess.read);

  // ------------------------------------------------------------------- methods

  @override
  Future<DBusMethodResponse> handleMethodCall(DBusMethodCall methodCall) async {
    switch (mprisCall(
      iface: methodCall.interface ?? '',
      name: methodCall.name,
      signature: methodCall.signature.value,
    )) {
      case MprisCall.raise:
        // Bring the window back: in background mode, a listener's way home
        // from the shell's media widget when Linthra has no window at all.
        _startApplicationAction((actions) => actions.raise());
        return DBusMethodSuccessResponse();
      case MprisCall.quit:
        // Not awaited on purpose: quitting releases the bus connection this
        // very call came in on, so the reply has to be sent first.
        _startApplicationAction((actions) => actions.quit());
        return DBusMethodSuccessResponse();
      case MprisCall.play:
        await _controller.play();
      case MprisCall.pause:
        await _controller.pause();
      case MprisCall.playPause:
        if (_player.playPausePauses(state: mprisState(_state))) {
          await _controller.pause();
        } else {
          await _controller.play();
        }
      case MprisCall.stop:
        await _controller.stop();
      case MprisCall.next:
        await _controller.skipToNext();
      case MprisCall.previous:
        await _controller.skipToPrevious();
      case MprisCall.seek:
        final int offset = (methodCall.values.first as DBusInt64).value;
        await _go(_player.seek(state: mprisState(_state), offsetUs: offset));
      case MprisCall.setPosition:
        await _go(_player.setPosition(
          state: mprisState(_state),
          trackId: (methodCall.values[0] as DBusObjectPath).value,
          positionUs: (methodCall.values[1] as DBusInt64).value,
        ));
      case MprisCall.notSupported:
        return DBusMethodErrorResponse.notSupported();
      case MprisCall.invalidArgs:
        return DBusMethodErrorResponse.invalidArgs();
      case MprisCall.unknownMethod:
        return DBusMethodErrorResponse.unknownMethod();
      case MprisCall.unknownInterface:
        return DBusMethodErrorResponse.unknownInterface();
    }
    return DBusMethodSuccessResponse();
  }

  /// Carries out a seek the Rust core decided on: the next track, a position,
  /// or nothing.
  Future<void> _go(MprisSeek seek) async {
    if (seek.next) {
      await _controller.skipToNext();
      return;
    }
    final int? position = seek.positionUs;
    if (position == null) return;
    // `Position` has no change signal (it would be one per tick): a shell
    // extrapolates it and listens for `Seeked`, so a seek from the shell is
    // announced, or its progress bar keeps the old position.
    await _controller.seek(Duration(microseconds: position));
    await _announceSeek(position);
  }

  /// Emits `Seeked` when the position moved in a way playback cannot explain,
  /// or a stall ended (see `Player::sync_seek` in the Rust core).
  ///
  /// A seek made in Linthra's own UI calls [PlaybackController.seek] directly
  /// and reaches this object only as a changed position on the state stream.
  /// Without this, a shell keeps extrapolating from the old position until the
  /// track changes, so its progress bar silently disagrees with the app.
  /// Called by [MprisMediaSession] on every state.
  Future<void> syncSeek() async {
    final int? position = _player.syncSeek(state: mprisState(_state));
    if (position == null) return;
    await _emitSeeked(position);
  }

  Future<void> _announceSeek(int position) async {
    // Recorded so the state tick that follows a seek made from the bus does not
    // read as a second, separate seek.
    _player.announced(state: mprisState(_state), positionUs: position);
    await _emitSeeked(position);
  }

  Future<void> _emitSeeked(int position) =>
      emitSignal(playerInterface, 'Seeked', <DBusValue>[DBusInt64(position)]);

  // ---------------------------------------------------------------- properties

  @override
  Future<DBusMethodResponse> getProperty(String interface, String name) async {
    final DBusValue? value = _property(interface, name);
    if (value == null) return DBusMethodErrorResponse.unknownProperty();
    return DBusGetPropertyResponse(value);
  }

  @override
  Future<DBusMethodResponse> getAllProperties(String interface) async {
    return DBusGetAllPropertiesResponse(properties(interface));
  }

  @override
  Future<DBusMethodResponse> setProperty(
    String interface,
    String name,
    DBusValue value,
  ) async {
    switch (mprisSetProperty(
      iface: interface,
      name: name,
      signature: value.signature.value,
      loopStatus: value is DBusString ? value.value : null,
    )) {
      case MprisSetProperty.loopOff:
        _controller.setRepeatMode(RepeatMode.off);
      case MprisSetProperty.loopOne:
        _controller.setRepeatMode(RepeatMode.one);
      case MprisSetProperty.loopAll:
        _controller.setRepeatMode(RepeatMode.all);
      case MprisSetProperty.shuffle:
        _controller.setShuffleEnabled((value as DBusBoolean).value);
      case MprisSetProperty.volume:
        // A shell's slider can hand over a hair above 1.0 through floating
        // point alone; the controller clamps it, and a level above zero
        // unmutes, the same as dragging Linthra's own slider up.
        _controller.setVolume((value as DBusDouble).value);
      case MprisSetProperty.invalidArgs:
        return DBusMethodErrorResponse.invalidArgs();
      case MprisSetProperty.readOnly:
        // Read/write in the spec, but Linthra can't change the playback rate.
        return DBusMethodErrorResponse.propertyReadOnly();
      case MprisSetProperty.unknown:
        return DBusMethodErrorResponse.unknownProperty();
    }
    return DBusMethodSuccessResponse();
  }

  /// Every property of [interface], as the bus sees them right now.
  ///
  /// Also what the change notification is diffed against, so there is one
  /// definition of "the current value" rather than one per call path.
  Map<String, DBusValue> properties(String interface) {
    if (interface == rootInterface) {
      return <String, DBusValue>{
        // True exactly when there is a window/process seam to act on, so a
        // shell only offers Quit and Raise where they do something.
        'CanQuit': DBusBoolean(_application != null),
        'CanRaise': DBusBoolean(_application != null),
        'HasTrackList': const DBusBoolean(false),
        'Identity': const DBusString(AppInfo.name),
        'DesktopEntry': const DBusString(desktopEntry),
        // Empty on purpose: Linthra plays its own library, not arbitrary URIs
        // handed to it over the bus.
        'SupportedUriSchemes': DBusArray.string(const <String>[]),
        'SupportedMimeTypes': DBusArray.string(const <String>[]),
      };
    }
    if (interface != playerInterface) return const <String, DBusValue>{};

    final MprisProperties p = _player.properties(state: mprisState(_state));
    return <String, DBusValue>{
      'PlaybackStatus': DBusString(p.playbackStatus),
      'LoopStatus': DBusString(p.loopStatus),
      'Rate': const DBusDouble(1.0),
      'Shuffle': DBusBoolean(p.shuffle),
      'Metadata': DBusDict.stringVariant(_metadata(p)),
      // The level actually heard, so a mute in Linthra reads as zero on the bus
      // rather than as an unchanged slider in the shell.
      'Volume': DBusDouble(p.volume),
      'Position': DBusInt64(p.positionUs),
      'MinimumRate': const DBusDouble(1.0),
      'MaximumRate': const DBusDouble(1.0),
      'CanGoNext': DBusBoolean(p.canGoNext),
      'CanGoPrevious': DBusBoolean(p.canGoPrevious),
      'CanPlay': DBusBoolean(p.canPlay),
      'CanPause': DBusBoolean(p.canPause),
      'CanSeek': DBusBoolean(p.canSeek),
      'CanControl': const DBusBoolean(true),
    };
  }

  DBusValue? _property(String interface, String name) =>
      properties(interface)[name];

  /// `Metadata`: the now-playing card a shell draws.
  ///
  /// Only fields the catalog actually knows are included: an absent artist is a
  /// missing key, not an empty string, so a shell renders its own layout
  /// instead of a blank line.
  Map<String, DBusValue> metadata() =>
      _metadata(_player.properties(state: mprisState(_state)));

  Map<String, DBusValue> _metadata(MprisProperties p) {
    final Track? track = _state.currentTrack;
    final String? trackId = p.trackId;
    if (track == null || trackId == null) return const <String, DBusValue>{};

    final Uri? art = _artUrl(track.artworkUri);
    final int? length = p.lengthUs;
    return <String, DBusValue>{
      'mpris:trackid': DBusObjectPath(trackId),
      if (length != null) 'mpris:length': DBusInt64(length),
      if (art != null) 'mpris:artUrl': DBusString(art.toString()),
      'xesam:title': DBusString(track.title),
      if (track.artistName != null)
        'xesam:artist': DBusArray.string(<String>[track.artistName!]),
      if (track.albumArtistName != null)
        'xesam:albumArtist': DBusArray.string(<String>[track.albumArtistName!]),
      if (track.albumName != null) 'xesam:album': DBusString(track.albumName!),
      if (track.trackNumber != null)
        'xesam:trackNumber': DBusInt32(track.trackNumber!),
    };
  }

  /// The cover a shell can load by itself, or null.
  ///
  /// Same rule as the Android media session's `artUri` for what may be
  /// published: a token-free `http(s)` image or a local `file:` passes through,
  /// an app-internal reference (Subsonic's `subsonic-cover:<id>`) only once its
  /// cover has been cached, and a credentialed URL never reaches the bus.
  ///
  /// Different *form* though. The cache hands Android a `content://` URI backed
  /// by Linthra's FileProvider, which nothing on a Linux desktop can open, so a
  /// shell would fetch nothing and draw no cover. This asks for the same entry
  /// as a `file:` URI instead, and refuses a `content:` it is given directly
  /// rather than publishing one a shell cannot use.
  Uri? _artUrl(Uri? artworkUri) {
    if (artworkUri == null) return null;
    if (artworkUri.isScheme('content')) return null;
    if (isPlatformLoadableArtwork(artworkUri)) return artworkUri;
    return _artwork?.cachedFileUri(artworkUri);
  }
}
