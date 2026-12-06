// The library's own words follow the chosen language, and every label a
// picker or a problem card shows has a French version that is not the English
// one left in place.
import 'package:flutter_test/flutter_test.dart';
import 'package:linthra/core/sources/local/folder_location.dart';
import 'package:linthra/core/sources/local/local_root_fault.dart';
import 'package:linthra/features/library/album_sort.dart';
import 'package:linthra/features/library/local_root_problem.dart';
import 'package:linthra/features/library/song_sort.dart';
import 'package:linthra/features/library/widgets/song_sort_button.dart';
import 'package:linthra/l10n/app_localizations_en.dart';
import 'package:linthra/l10n/app_localizations_fr.dart';

void main() {
  final AppLocalizationsEn en = AppLocalizationsEn();
  final AppLocalizationsFr fr = AppLocalizationsFr();

  test('every song sort has its own French label', () {
    final Set<String> labels = <String>{};
    for (final SongSort sort in SongSort.values) {
      final String label = songSortLabel(fr, sort);
      expect(label, isNot(songSortLabel(en, sort)), reason: '$sort');
      labels.add(label);
    }
    expect(labels, hasLength(SongSort.values.length));
  });

  test('every album sort has its own French label', () {
    final Set<String> labels = <String>{};
    for (final AlbumSort sort in AlbumSort.values) {
      labels.add(albumSortLabel(fr, sort));
    }
    expect(labels, hasLength(AlbumSort.values.length));
  });

  test('a broken local folder is explained in French', () {
    for (final LocalRootFault fault in LocalRootFault.values) {
      final LocalRootProblemPresentation french = localRootProblemPresentation(
        fr,
        fault,
        location: FolderLocation.parse('/media/usb/Music'),
      );
      final LocalRootProblemPresentation english = localRootProblemPresentation(
        en,
        fault,
        location: FolderLocation.parse('/media/usb/Music'),
      );
      expect(french.title, isNot(english.title), reason: '$fault');
      expect(french.explanation, isNot(english.explanation), reason: '$fault');
    }
  });
}
