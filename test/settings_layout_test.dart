import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:streaming_shared_preferences/streaming_shared_preferences.dart';
import 'package:words625/application/theme_notifier.dart';
import 'package:words625/views/home/components/bottom_navigator.dart';
import 'package:words625/views/settings/theme_menu.dart';
import 'package:words625/di/injection.dart';
import 'package:words625/service/locator.dart';
import 'package:words625/views/settings/settings_page.dart';
import 'package:words625/views/theme.dart';

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    debugResetStreamingSharedPreferencesInstance();
    getIt.registerSingleton<AppPrefs>(
      AppPrefs(await StreamingSharedPreferences.instance),
    );
  });
  tearDownAll(() => getIt.unregister<AppPrefs>());
  setUp(() async {
    await getIt<AppPrefs>().setString(PrefsConstants.themePalette, 'peacock');
    await getIt<AppPrefs>().setString(PrefsConstants.themeMode, 'dark');
  });
  for (final width in [320.0, 400.0]) {
    testWidgets(
      'welcome theme survives route replacement and leaves room for the signed-in page at $width',
      (tester) async {
        tester.view.physicalSize = Size(width, 740);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
          ProviderScope(
            child: Consumer(
              builder: (context, ref, _) {
                final palette = ref.watch(paletteProvider);
                return MaterialApp(
                  theme: buildAppTheme(palette, Brightness.light),
                  darkTheme: buildAppTheme(palette, Brightness.dark),
                  themeMode: ref.watch(themeModeProvider),
                  home: const Scaffold(body: Center(child: ThemeMenu())),
                );
              },
            ),
          ),
        );
        await tester.pumpAndSettle();
        ThemeData theme() =>
            Theme.of(tester.element(find.byType(Scaffold).last));
        expect(theme().extension<VarnamalaColors>()!.scene, AppScene.lagoon);
        expect(theme().brightness, Brightness.dark);
        await tester.tap(find.byTooltip('Choose theme'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Orbit'));
        await tester.pumpAndSettle();
        tester
            .state<NavigatorState>(find.byType(Navigator))
            .pushReplacement(
              MaterialPageRoute<void>(
                builder: (_) => Scaffold(
                  body: const SettingsPage(),
                  bottomNavigationBar: BottomNavigator(
                    currentIndex: 2,
                    onPress: (_) {},
                  ),
                ),
              ),
            );
        await tester.pumpAndSettle();
        expect(theme().extension<VarnamalaColors>()!.scene, AppScene.orbit);
        expect(
          tester.getTopLeft(find.byType(NavigationBar)).dy,
          greaterThan(640),
        );
        expect(
          tester
              .widget<ChoiceChip>(find.widgetWithText(ChoiceChip, 'Orbit'))
              .selected,
          isTrue,
        );
        await tester.tap(find.widgetWithText(ChoiceChip, 'Lagoon'));
        await tester.pumpAndSettle();
        expect(theme().brightness, Brightness.light);
        expect(
          tester
              .widget<ChoiceChip>(find.widgetWithText(ChoiceChip, 'Lagoon'))
              .selected,
          isTrue,
        );
        await tester.tap(find.text('Dark'));
        await tester.pumpAndSettle();
        expect(theme().brightness, Brightness.dark);
        expect(theme().extension<VarnamalaColors>()!.scene, AppScene.lagoon);
        final guides = find.text('Stroke guides');
        await tester.ensureVisible(guides);
        await tester.pumpAndSettle();
        final pref = getIt<AppPrefs>().preferences.getBool(
          PrefsConstants.strokeGuides,
          defaultValue: true,
        );
        final before = pref.getValue();
        await tester.tap(guides);
        await tester.pumpAndSettle();
        expect(pref.getValue(), !before);
        expect(tester.takeException(), isNull);
      },
    );
  }
}
