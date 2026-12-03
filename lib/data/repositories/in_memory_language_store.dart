import '../../core/models/language_preference.dart';
import '../../core/repositories/language_store.dart';

/// Test-friendly [LanguageStore] that keeps one value in memory.
class InMemoryLanguageStore implements LanguageStore {
  InMemoryLanguageStore([this._preference]);

  LanguagePreference? _preference;

  /// The last written value, for assertions.
  LanguagePreference? get preference => _preference;

  @override
  Future<LanguagePreference?> read() async => _preference;

  @override
  Future<void> write(LanguagePreference preference) async {
    _preference = preference;
  }
}
