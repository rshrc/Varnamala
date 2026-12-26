import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:streaming_shared_preferences/streaming_shared_preferences.dart';
import 'package:words625/application/language_provider.dart';
import 'package:words625/courses/story.dart';
import 'package:words625/di/injection.dart';
import 'package:words625/service/locator.dart';
import 'package:words625/views/story/shelf/story_shelf.dart';
import 'package:words625/views/story/shelf/widgets/story_episode_card.dart';
import 'package:words625/views/story/shelf/widgets/story_season_heading.dart';
import 'package:words625/views/theme.dart';

// Their own file: the shelf index is cached for the session, so a shelf test
// that starts loading it and ends without waiting leaves the load stuck on its
// fake clock, and every later shelf in the run waits on it.
void main() {
  // Fetched in setUp, outside the widget test's fake clock: awaited inside it,
  // the second test in a file waits forever on the instance the first made.
  late StreamingSharedPreferences preferences;
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    debugResetStreamingSharedPreferencesInstance();
    preferences = await StreamingSharedPreferences.instance;
  });

  testWidgets(
    'seasons read in order, and search finds an episode by title or meaning',
    (tester) async {
      tester.view.physicalSize = const Size(800, 4000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        ChangeNotifierProvider(
          create: (_) => LanguageProvider(AppPrefs(preferences)),
          child: MaterialApp(
            theme: VarnamalaTheme.lightTheme,
            home: const Scaffold(body: StoryShelf()),
          ),
        ),
      );
      // The episodes load from the asset bundle, off the fake clock.
      for (
        var i = 0;
        i < 20 && find.byType(StorySeasonHeading).evaluate().isEmpty;
        i++
      ) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 100)),
        );
        await tester.pump();
      }

      final headings = tester
          .widgetList<StorySeasonHeading>(find.byType(StorySeasonHeading))
          .map((heading) => heading.name)
          .toList();
      expect(headings.first, 'Season one');
      expect(headings, contains('Season two: The Lake'));

      await tester.enterText(find.byType(TextField), 'the lake');
      await tester.pump();
      expect(find.byType(StoryEpisodeCard), findsOneWidget);
      expect(find.text('kere'), findsOneWidget);
      expect(
        tester.widget<StorySeasonHeading>(find.byType(StorySeasonHeading)).name,
        'Season two: The Lake',
      );

      await tester.enterText(find.byType(TextField), 'zzzz');
      await tester.pump();
      expect(find.byType(StoryEpisodeCard), findsNothing);
      expect(find.text('No episode matches "zzzz".'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('continue watching names the episode and where the learner '
      'stopped, and the episodes say what was watched', (tester) async {
    // Its own clock: two calls in one microsecond would tie on watchedAt.
    var now = DateTime(2026, 12, 22, 9);
    final progress = StoryProgressStore(preferences, clock: () => now)
      ..finished('kn', 's2e01', lines: 46);
    now = now.add(const Duration(minutes: 1));
    progress.reached('kn', 's2e02', line: 9, lines: 31);
    getIt.registerSingleton<StoryProgressStore>(progress);
    addTearDown(() => getIt.unregister<StoryProgressStore>());
    tester.view.physicalSize = const Size(800, 4000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => LanguageProvider(AppPrefs(preferences)),
        child: MaterialApp(
          theme: VarnamalaTheme.lightTheme,
          home: const Scaffold(body: StoryShelf()),
        ),
      ),
    );
    for (
      var i = 0;
      i < 20 && find.text('Continue watching').evaluate().isEmpty;
      i++
    ) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pump();
    }

    expect(find.text('Continue watching'), findsOneWidget);
    expect(find.text('Season two: The Lake · Episode 2'), findsOneWidget);
    expect(find.text('Line 10 of 31'), findsOneWidget);
    expect(find.text('Continue'), findsOneWidget);
    expect(find.textContaining('Watched ·'), findsOneWidget);
    expect(find.textContaining('% watched ·'), findsOneWidget);

    now = now.add(const Duration(minutes: 1));
    // Finishing it turns the card into "Up next" for episode 3.
    progress.finished('kn', 's2e02', lines: 31);
    await tester.pump();
    expect(find.text('Up next'), findsOneWidget);
    expect(find.text('Start episode 3'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
