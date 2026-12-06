// The Settings pages read in the chosen language.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:linthra/features/settings/hub/connections_settings_screen.dart';
import 'package:linthra/l10n/app_localizations.dart';

void main() {
  testWidgets('the Connections page reads in French', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          locale: Locale('fr'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: ConnectionsSettingsScreen(),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Connexions'), findsWidgets);
    expect(find.text('Musique'), findsOneWidget);
    expect(find.text('Music'), findsNothing);
  });
}
