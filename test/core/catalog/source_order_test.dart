import 'package:flutter_test/flutter_test.dart';
import 'package:linthra/core/catalog/source_capability.dart';
import 'package:linthra/core/catalog/source_order.dart';

typedef _Cand = ({String tag, PlaybackSourceCapability cap});

_Cand _cand(String tag, SourceDelivery delivery, {int? bitrate}) => (
      tag: tag,
      cap: PlaybackSourceCapability(
        sourceId: delivery == SourceDelivery.localFile ? 'local' : 'jellyfin',
        providerType: delivery == SourceDelivery.localFile
            ? SourceProviderType.local
            : SourceProviderType.jellyfin,
        delivery: delivery,
        bitrateKbps: bitrate,
      ),
    );

List<String> _order(List<_Cand> candidates) =>
    orderPlaybackCandidates(candidates, (_Cand c) => c.cap)
        .map((_Cand c) => c.tag)
        .toList();

void main() {
  test('a downloaded or on-device copy goes before any server copy', () {
    expect(
      _order(<_Cand>[
        _cand('remote', SourceDelivery.remoteStream),
        _cand('cache', SourceDelivery.cache),
        _cand('local', SourceDelivery.localFile),
      ]),
      <String>['cache', 'local', 'remote'],
    );
  });

  test('server copies keep the default order, whatever their bitrate', () {
    expect(
      _order(<_Cand>[
        _cand('low', SourceDelivery.remoteStream, bitrate: 128),
        _cand('high', SourceDelivery.remoteStream, bitrate: 320),
        _cand('unknown', SourceDelivery.unknown),
      ]),
      <String>['low', 'high', 'unknown'],
    );
  });

  test('offline copies keep their default order among themselves', () {
    expect(
      _order(<_Cand>[
        _cand('remote', SourceDelivery.remoteStream),
        _cand('local', SourceDelivery.localFile),
        _cand('cache', SourceDelivery.cache),
      ]),
      <String>['local', 'cache', 'remote'],
    );
  });

  test('empty and single lists come back unchanged', () {
    expect(_order(<_Cand>[]), isEmpty);
    expect(_order(<_Cand>[_cand('only', SourceDelivery.remoteStream)]),
        <String>['only']);
  });
}
