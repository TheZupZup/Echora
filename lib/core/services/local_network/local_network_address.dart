import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import '../../native/api/local_network.dart';

/// Whether a server host sits on the local network as Android 17 defines it
/// for ACCESS_LOCAL_NETWORK.
enum HostLocality {
  /// Resolves to a local network address: the permission applies.
  local,

  /// Resolves only to internet (or loopback) addresses: the permission has
  /// nothing to do with it.
  internet,

  /// The name didn't resolve (offline, a typo, DNS down). Nothing can be said,
  /// so nothing is blocked or asked on its account.
  unknown,
}

/// Looks a host name up. Swappable so tests never touch real DNS.
typedef HostLookup = Future<List<InternetAddress>> Function(String host);

/// Whether [address] is a local network address under Android's definition:
/// the RFC 1918 private ranges, carrier-grade NAT space, link-local, multicast
/// and broadcast, plus IPv6 unique-local and link-local. Decided in the Rust
/// core (native/linthra_core/src/local_network.rs), against what the Dart
/// rules answered (test/fixtures/local_network_cases.txt).
///
/// Loopback is deliberately not local: it never leaves the device, and Android
/// keeps it out of the permission's scope.
bool isLocalNetworkAddress(InternetAddress address) =>
    localNetworkAnyLocal(addresses: <Uint8List>[address.rawAddress]);

/// Lists the names of the device's network interfaces. Swappable so tests
/// never depend on the machine they run on.
typedef InterfaceNameLister = Future<List<String>> Function();

Future<List<String>> _systemInterfaceNames() async => <String>[
      for (final NetworkInterface interface
          in await NetworkInterface.list(includeLinkLocal: true))
        interface.name,
    ];

/// Whether [name] is a VPN tunnel: Android's VpnService (`tun`), WireGuard's
/// kernel driver (`wg`), the platform IKEv2 VPN (`ipsec`) and the legacy
/// PPTP/L2TP ones (`ppp`). Android's 464XLAT interface (`v4-wlan0`) is not a
/// VPN and doesn't match.
bool isVpnInterfaceName(String name) => localNetworkIsVpnInterface(name: name);

/// Whether a VPN tunnel is up on the device. Android's local network
/// permission covers Wi-Fi and Ethernet, not a VPN, so behind one a private
/// address may not be on the local network at all. Never throws: anything
/// that can't be read counts as no VPN.
Future<bool> vpnInterfaceUp({
  InterfaceNameLister list = _systemInterfaceNames,
  Duration timeout = const Duration(seconds: 1),
}) async {
  try {
    final List<String> names = await list().timeout(timeout);
    return names.any(isVpnInterfaceName);
  } catch (_) {
    return false;
  }
}

/// Classifies [host] (a URL's host part), resolving it when it is a name.
///
/// DNS itself is outside the permission (Android exempts the device's own
/// resolver), so the lookup is safe to make before anything is granted. A
/// `.local` name is local by definition: resolving it is multicast DNS, which
/// is local traffic itself. Never throws.
Future<HostLocality> classifyHost(
  String host, {
  HostLookup lookup = InternetAddress.lookup,
  Duration timeout = const Duration(seconds: 3),
}) async {
  // What the name alone says is decided in the Rust core
  // (native/linthra_core/src/local_network.rs); the lookup stays here.
  final HostClass named = localNetworkClassify(host: host);
  switch (named.kind) {
    case HostKind.local:
      return HostLocality.local;
    case HostKind.internet:
      return HostLocality.internet;
    case HostKind.unknown:
      return HostLocality.unknown;
    case HostKind.lookup:
      break;
  }
  final String name = named.lookup!;
  try {
    final List<InternetAddress> addresses = await lookup(name).timeout(timeout);
    if (addresses.isEmpty) return HostLocality.unknown;
    return localNetworkAnyLocal(addresses: <Uint8List>[
      for (final InternetAddress address in addresses) address.rawAddress,
    ])
        ? HostLocality.local
        : HostLocality.internet;
  } catch (_) {
    return HostLocality.unknown;
  }
}
