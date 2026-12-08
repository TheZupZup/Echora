import 'package:flutter_test/flutter_test.dart';
import 'package:linthra/data/repositories/retired_preferences.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('an old playback source strategy choice is removed on startup',
      () async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'playback_source_strategy_v1': 'preferHighestQuality',
      'default_provider_source_id_v1': 'subsonic',
    });

    await forgetRetiredPreferences();

    final SharedPreferences preferences = await SharedPreferences.getInstance();
    expect(preferences.containsKey('playback_source_strategy_v1'), isFalse);
    // Settings that still exist are left alone.
    expect(preferences.getString('default_provider_source_id_v1'), 'subsonic');
  });

  test('a preferences file without retired keys is left unchanged', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'theme_mode_v1': 'dark',
    });

    await forgetRetiredPreferences();

    final SharedPreferences preferences = await SharedPreferences.getInstance();
    expect(preferences.getKeys(), <String>{'theme_mode_v1'});
  });
}
