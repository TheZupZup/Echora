// The local music scan summary builds sentences from counts, so French needs
// its own plural and word order.
import 'package:flutter_test/flutter_test.dart';
import 'package:linthra/l10n/app_localizations_en.dart';
import 'package:linthra/l10n/app_localizations_fr.dart';

void main() {
  final AppLocalizationsEn en = AppLocalizationsEn();
  final AppLocalizationsFr fr = AppLocalizationsFr();

  test('scan counts follow each language plural rules', () {
    expect(en.localCountFiles(1), '1 file');
    expect(en.localCountFiles(3), '3 files');
    expect(fr.localCountFiles(1), '1 fichier');
    expect(fr.localCountFiles(3), '3 fichiers');
    expect(fr.localScanAdded(1), 'Dernière analyse : 1 titre ajouté');
    expect(fr.localScanAdded(12), 'Dernière analyse : 12 titres ajoutés');
  });

  test('the unreadable names hint agrees with its count in French', () {
    expect(fr.localHintBadNames(1), contains('Le renommer'));
    expect(fr.localHintBadNames(2), contains('Les renommer'));
  });

  test('the partial scan hint names both counts', () {
    expect(fr.localHintPartial(1, 3), startsWith('1 dossier sur 3 n’a'));
    expect(fr.localHintPartial(2, 3), startsWith('2 dossiers sur 3 n’ont'));
  });
}
