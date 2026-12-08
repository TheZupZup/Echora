import 'dart:io';

import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';

/// Points every path_provider directory into one throwaway folder, before
/// anything reads a preference or opens the catalog.
///
/// The app keeps its preferences, the SQLite catalog, the artwork caches and
/// offline copies under these directories, so a run on a developer's own
/// machine would otherwise start from (and write into) their real profile.
/// On CI it is what makes every run a first launch.
class ThrowawayAppStorage extends PathProviderPlatform {
  ThrowawayAppStorage(this.root);

  final Directory root;

  static Future<ThrowawayAppStorage> install() async {
    final Directory root =
        await Directory.systemTemp.createTemp('linthra_integration_profile_');
    final ThrowawayAppStorage storage = ThrowawayAppStorage(root);
    PathProviderPlatform.instance = storage;
    return storage;
  }

  Future<void> delete() async {
    if (root.existsSync()) await root.delete(recursive: true);
  }

  String _dir(String name) {
    final Directory directory = Directory('${root.path}/$name');
    directory.createSync(recursive: true);
    return directory.path;
  }

  @override
  Future<String?> getTemporaryPath() async => _dir('tmp');

  @override
  Future<String?> getApplicationSupportPath() async => _dir('support');

  @override
  Future<String?> getApplicationDocumentsPath() async => _dir('documents');

  @override
  Future<String?> getApplicationCachePath() async => _dir('cache');

  @override
  Future<String?> getLibraryPath() async => _dir('library');

  @override
  Future<String?> getExternalStoragePath() async => _dir('external');

  @override
  Future<List<String>?> getExternalCachePaths() async => <String>[
        _dir('external-cache'),
      ];

  @override
  Future<List<String>?> getExternalStoragePaths(
          {StorageDirectory? type}) async =>
      <String>[_dir('external')];

  @override
  Future<String?> getDownloadsPath() async => _dir('downloads');
}
