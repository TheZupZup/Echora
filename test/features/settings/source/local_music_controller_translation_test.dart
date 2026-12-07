import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:linthra/core/models/app_language.dart';
import 'package:linthra/data/repositories/in_memory_music_library_repository.dart';
import 'package:linthra/data/repositories/in_memory_selected_music_folder_repository.dart';
import 'package:linthra/data/repositories/music_library_repository_provider.dart';
import 'package:linthra/data/repositories/selected_music_folder_repository_provider.dart';
import 'package:linthra/features/language/app_language_controller.dart';
import 'package:linthra/features/library/library_providers.dart';
import 'package:linthra/features/settings/source/local_music_controller.dart';
import 'package:linthra/l10n/app_localizations.dart';

import '../../library/fake_audio_file_scanner.dart';
import '../../library/fake_folder_picker_service.dart';

ProviderContainer _french({
  required List<String> files,
  String? folder = '/music',
}) {
  final ProviderContainer container = ProviderContainer(
    overrides: <Override>[
      initialAppLanguageProvider.overrideWithValue(AppLanguage.french),
      folderPickerServiceProvider
          .overrideWithValue(FakeFolderPickerService(folder: folder)),
      selectedMusicFolderRepositoryProvider
          .overrideWithValue(InMemorySelectedMusicFolderRepository()),
      musicLibraryRepositoryProvider
          .overrideWithValue(InMemoryMusicLibraryRepository()),
      audioFileScannerProvider
          .overrideWithValue(FakeAudioFileScanner(files: files)),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

void main() {
  final AppLocalizations en = lookupAppLocalizations(const Locale('en'));
  final AppLocalizations fr = lookupAppLocalizations(const Locale('fr'));

  group('Local music card in French', () {
    test('a scan that finds music says so in French', () async {
      final ProviderContainer container =
          _french(files: const <String>['/music/a.mp3']);

      await container.read(localMusicControllerProvider.notifier).pickFolder();

      final LocalMusicActionState state =
          container.read(localMusicControllerProvider);
      expect(state.message, 'Ajout de 1 titre depuis ce dossier.');
      expect(state.isError, isFalse);
    });

    test('a folder with nothing playable says so in French', () async {
      final ProviderContainer container =
          _french(files: const <String>['/music/cover.jpg']);

      await container.read(localMusicControllerProvider.notifier).pickFolder();

      expect(
        container.read(localMusicControllerProvider).message,
        'Aucun audio lisible trouvé dans ce dossier.',
      );
    });

    test('adding a folder the library already covers is said in French',
        () async {
      final ProviderContainer container =
          _french(files: const <String>['/music/a.mp3']);
      final LocalMusicController controller =
          container.read(localMusicControllerProvider.notifier);
      await controller.pickFolder();

      await controller.addFolder();

      expect(
        container.read(localMusicControllerProvider).message,
        fr.localMusicFolderAlreadyAdded,
      );
    });
  });

  group('counts', () {
    test('the English wording is unchanged', () {
      expect(en.localMusicTracksCount(1), '1 track');
      expect(en.localMusicTracksCount(3), '3 tracks');
      expect(en.localMusicSourceFolders(1), '1 folder');
      expect(en.localMusicSourceFolders(2), '2 folders');
      expect(
        en.localMusicUnavailableNote(2),
        '2 folders could not be read, so their music was kept as it was.',
      );
    });

    test('French agrees in number', () {
      expect(fr.localMusicTracksCount(1), '1 titre');
      expect(fr.localMusicTracksCount(3), '3 titres');
      expect(fr.localMusicSourceFolders(1), '1 dossier');
      expect(fr.localMusicSourceFolders(2), '2 dossiers');
      expect(fr.localMusicUnavailableNote(1), contains('1 dossier n’a pas'));
      expect(fr.localMusicUnavailableNote(2), contains('2 dossiers n’ont pas'));
    });
  });
}
