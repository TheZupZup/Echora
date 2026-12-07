import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:linthra/core/services/local_network/local_network_address.dart';

/// Replays test/fixtures/local_network_cases.txt: hosts, addresses and
/// interface names with what the Dart rules answered before they moved to
/// the Rust core (native/linthra_core/src/local_network.rs replays the same
/// file). A host that was looked up got no addresses back, so it read as
/// unknown; the case records the name that was asked for.
///
/// A scope naming an interface (`fe80::1%eth0`) depends on the machine, so
/// those cases are tested against this machine's own interfaces instead.
void main() {
  final List<Map<String, Object?>> cases =
      File('test/fixtures/local_network_cases.txt')
          .readAsLinesSync()
          .map((String l) => jsonDecode(l) as Map<String, Object?>)
          .toList();

  test('every recorded host, address and interface reads the same', () async {
    final Map<String, int> counts = <String, int>{};
    for (final Map<String, Object?> c in cases) {
      final String call = c['call']! as String;
      switch (call) {
        case 'host':
          String? looked;
          final HostLocality got = await classifyHost(
            c['in']! as String,
            lookup: (String name) async {
              looked = name;
              return <InternetAddress>[];
            },
          );
          expect(
              <Object?>[looked, got.name], <Object?>[c['lookup'], c['result']],
              reason: jsonEncode(c));
        case 'address':
          final Uint8List raw = Uint8List.fromList(<int>[
            for (final Object? b in c['in']! as List<Object?>) b! as int,
          ]);
          expect(
            isLocalNetworkAddress(InternetAddress.fromRawAddress(raw)),
            c['result'],
            reason: jsonEncode(c),
          );
        case 'vpn':
          expect(isVpnInterfaceName(c['in']! as String), c['result'],
              reason: jsonEncode(c));
        default:
          fail('unknown call $call');
      }
      counts[call] = (counts[call] ?? 0) + 1;
    }
    expect(counts, <String, int>{'host': 3990, 'address': 3000, 'vpn': 22});
  });

  test('a scope naming an interface the device has is an address', () async {
    final List<NetworkInterface> interfaces = await NetworkInterface.list(
      includeLoopback: true,
      includeLinkLocal: true,
    );
    final HostLocality got = await classifyHost(
      'fe80::1%${interfaces.first.name}',
      lookup: (String name) async => fail('looked up $name'),
    );
    expect(got, HostLocality.local);
  });

  test('a scope naming a missing interface is looked up', () async {
    String? looked;
    await classifyHost(
      'fe80::1%linthra-no-such-if',
      lookup: (String name) async {
        looked = name;
        return <InternetAddress>[];
      },
    );
    expect(looked, 'fe80::1%linthra-no-such-if');
  });
}
