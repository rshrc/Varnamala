import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:streaming_shared_preferences/streaming_shared_preferences.dart';
import 'package:words625/application/course_provider.dart';
import 'package:words625/application/language_provider.dart';
import 'package:words625/core/enums.dart';
import 'package:words625/core/language_info.dart';
import 'package:words625/core/language_region.dart';
import 'package:words625/views/choose_language/components/language_region_tile.dart';
import 'package:words625/service/locator.dart';
import 'package:words625/views/choose_language/choose_language_page.dart';
import 'package:words625/views/theme.dart';

void main() {
  testWidgets('first-time learner must explicitly choose a language', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 690);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    SharedPreferences.setMockInitialValues({});
    debugResetStreamingSharedPreferencesInstance();
    final preferences = await StreamingSharedPreferences.instance;
    final languageProvider = LanguageProvider(AppPrefs(preferences));

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: languageProvider),
          ChangeNotifierProvider(create: (_) => CourseProvider()),
        ],
        child: MaterialApp(
          theme: VarnamalaTheme.lightTheme,
          home: const LangChoicePage(),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('What do you want to learn?'), findsOneWidget);
    final sections = tester
        .widgetList<LanguageRegionTile>(
          find.byType(LanguageRegionTile, skipOffstage: false),
        )
        .toList();
    expect(sections.map((s) => s.region), [
      LanguageRegion.southAsia,
      LanguageRegion.europe,
      LanguageRegion.africa,
      LanguageRegion.americas,
      LanguageRegion.europe,
      LanguageRegion.africa,
      LanguageRegion.oceania,
    ]);
    // Debug builds can choose drafts too, so every language in the app is in
    // the first four sections, and only languages still to come after them.
    expect(
      sections.take(4).fold<int>(0, (sum, s) => sum + s.count),
      supportedLanguages.length,
    );
    expect(
      find.byType(SliverGrid, skipOffstage: false),
      findsNWidgets(sections.length),
    );

    expect(find.byIcon(Icons.arrow_back), findsNothing);
    expect(languageProvider.canConfirmSelection, isFalse);

    await tester.tap(find.text('Assamese'));
    await tester.pump();

    expect(languageProvider.canConfirmSelection, isTrue);

    // Closing a section preserves the choice and leaves the others open.
    final chosen = languageProvider.selectedLanguage;
    await tester.tap(find.text('South Asia'));
    await tester.pumpAndSettle();
    expect(find.text('Assamese'), findsNothing);
    expect(find.text('Selected · Assamese'), findsOneWidget);
    expect(find.text('German'), findsOneWidget);
    expect(
      find.byType(SliverGrid, skipOffstage: false),
      findsNWidgets(sections.length - 1),
    );
    expect(languageProvider.selectedLanguage, chosen);
    expect(languageProvider.canConfirmSelection, isTrue);

    await tester.tap(find.text('German'));
    await tester.pumpAndSettle();
    expect(languageProvider.selectedLanguage, TargetLanguage.german);
    expect(find.text('Selected · Assamese'), findsNothing);
    expect(find.text('Assamese'), findsNothing);
    await tester.tap(find.text('South Asia'));
    await tester.pumpAndSettle();
    expect(find.text('Assamese'), findsOneWidget);
    expect(
      find.byType(SliverGrid, skipOffstage: false),
      findsNWidgets(sections.length),
    );

    for (final language in [
      TargetLanguage.zulu,
      TargetLanguage.cherokee,
      TargetLanguage.navajo,
      TargetLanguage.quechua,
    ]) {
      final name = languageInfo(language).englishName;
      await tester.scrollUntilVisible(
        find.text(name),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text(name));
      await tester.pumpAndSettle();
      expect(languageProvider.selectedLanguage, language);
      expect(
        tester
            .widget<FilledButton>(find.widgetWithText(FilledButton, 'Continue'))
            .onPressed,
        isNotNull,
      );
    }

    // A coming-soon language explains itself without changing the selection.
    await tester.scrollUntilVisible(
      find.text('Yoruba'),
      250,
      scrollable: find.byType(Scrollable).first,
    );

    await tester.pumpAndSettle();
    await tester.tap(find.text('Yoruba'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.textContaining('Yoruba is coming soon'), findsOneWidget);
    expect(languageProvider.selectedLanguage, TargetLanguage.quechua);
  });
}
