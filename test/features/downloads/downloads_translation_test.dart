// The Downloads screen's sentences are built from counts and a collection
// name, so each language has to get its own plural and word order right.
import 'package:flutter_test/flutter_test.dart';
import 'package:linthra/core/models/bulk_download_summary.dart';
import 'package:linthra/core/repositories/download_repository.dart';
import 'package:linthra/features/downloads/download_messages.dart';
import 'package:linthra/l10n/app_localizations_fr.dart';

void main() {
  final AppLocalizationsFr fr = AppLocalizationsFr();

  test('a finished batch is reported in French', () {
    const BulkDownloadSummary all = BulkDownloadSummary(
      label: 'Abbey Road',
      total: 3,
      offlineNow: 3,
      downloaded: 3,
    );
    expect(
      bulkDownloadMessage(fr, all),
      'Les 3 titres de « Abbey Road » sont disponibles hors ligne.',
    );
    const BulkDownloadSummary partial = BulkDownloadSummary(
      label: 'Abbey Road',
      total: 3,
      offlineNow: 2,
      downloaded: 2,
      failed: 1,
    );
    expect(
      bulkDownloadMessage(fr, partial),
      '2 titres sur 3 téléchargés depuis « Abbey Road ». 1 a échoué. '
      'Réessayez-le depuis Téléchargements.',
    );
  });

  test('a batch held back by the network explains itself in French', () {
    const BulkDownloadSummary held = BulkDownloadSummary(
      label: 'Mix',
      total: 2,
      waitingForNetwork: 2,
      waitingReason: DownloadRequestOutcome.waitingForConnection,
    );
    expect(
      bulkDownloadMessage(fr, held),
      '2 titres de « Mix » sont en file d’attente. Vous êtes hors ligne. '
      'Ils démarreront automatiquement au retour de la connexion.',
    );
  });

  test('a refused download names its reason in French', () {
    expect(
      cacheStorageMessage(fr, const CacheStorageException()),
      contains('espace de cache'),
    );
    expect(
      cacheStorageMessage(
        fr,
        const CacheStorageException('x', CacheStorageFault.recordNotSaved),
      ),
      contains('stockage'),
    );
  });
}
