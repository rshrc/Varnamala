import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:streaming_shared_preferences/streaming_shared_preferences.dart';
import 'package:words625/application/audio_controller.dart';
import 'package:words625/application/game_provider.dart';
import 'package:words625/application/language_provider.dart';
import 'package:words625/application/match_provider.dart';
import 'package:words625/core/enums.dart';
import 'package:words625/di/injection.dart';
import 'package:words625/service/locator.dart';
import 'package:words625/service/speech_service.dart';
import 'package:words625/views/match/components/match_results.dart';
import 'package:words625/views/match/components/match_tile.dart';
import 'package:words625/views/match/match_page.dart';
import 'package:words625/views/theme.dart';

class _SilentAudio implements AudioController {
  @override
  dynamic noSuchMethod(Invocation invocation) => Future<void>.value();
}

/// Takes the banked score and stores nothing.
class _Game implements GameProvider {
  @override
  dynamic noSuchMethod(Invocation invocation) => Future<void>.value();
}

/// Every word can be heard, and nothing is read aloud.
class _Speech implements SpeechService {
  @override
  Future<bool> canSay(
    String text,
    TargetLanguage language, {
    String? script,
  }) async => true;

  @override
  dynamic noSuchMethod(Invocation invocation) => Future<void>.value();
}

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    getIt.registerSingleton<AppPrefs>(
      AppPrefs(await StreamingSharedPreferences.instance),
    );
  });

  tearDown(() => getIt.reset());

  for (final (language, size, runs) in [
    (TargetLanguage.kannada, const Size(402, 874), 1),
    (TargetLanguage.german, const Size(402, 874), 1),
    (TargetLanguage.kannada, const Size(1280, 800), 3),
    (TargetLanguage.hindi, const Size(320, 568), 2),
  ]) {
    testWidgets(
      '${runs == 1 ? 'a' : '$runs'} ${language.name} game${runs == 1 ? '' : 's'} at ${size.width.toInt()}x${size.height.toInt()} reach the results',
      (tester) async {
        getIt.registerSingleton<SpeechService>(_Speech());
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        Provider.debugCheckInvalidValueType = null;

        final match = MatchProvider(_SilentAudio());
        final languages = LanguageProvider(getIt<AppPrefs>())
          ..selectedLanguage = language;
        await tester.pumpWidget(
          MultiProvider(
            providers: [
              ChangeNotifierProvider<MatchProvider>.value(value: match),
              ChangeNotifierProvider<LanguageProvider>.value(value: languages),
              Provider<GameProvider>.value(value: _Game()),
            ],
            child: MaterialApp(
              theme: buildAppTheme(paletteById('lagoon'), Brightness.light),
              home: const MatchPage(),
            ),
          ),
        );
        // The page reads the learner's words from the bundled courses.
        for (var i = 0; i < 40 && !match.wordsLoaded; i++) {
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 50)),
          );
          await tester.pump();
        }
        await tester.pump();
        expect(match.wordsLoaded, isTrue);
        expect(
          match.learnedCount,
          greaterThanOrEqualTo(MatchProvider.boardSize),
        );

        await tester.tap(find.text('Word Match'));
        for (var run = 1; run <= runs; run++) {
          await tester.pump(const Duration(seconds: 1));
          expect(
            find.byType(MatchTile),
            findsNWidgets(MatchProvider.boardSize * 2),
          );

          // A miss, then matches by tapping the tiles themselves.
          final [first, second, ...] = match.prompts;
          match
            ..selectPrompt(first)
            ..selectAnswer(match.pairsInPlay[second]!);
          await tester.pump(const Duration(milliseconds: 600));
          for (var i = 0; i < 4 + run * 2; i++) {
            final prompt = match.prompts[i % match.prompts.length];
            final answer = match.pairsInPlay[prompt]!;
            await tester.tap(find.byKey(ValueKey(prompt)).hitTestable());
            await tester.tap(find.byKey(ValueKey(answer)).hitTestable());
            await tester.pump(const Duration(milliseconds: 800));
          }
          expect(match.totalMatches, 4 + run * 2);

          await tester.pump(Duration(seconds: match.secondsRemaining + 1));
          await tester.pump(const Duration(seconds: 2));
          expect(tester.takeException(), isNull);
          expect(find.byType(MatchResults), findsOneWidget);
          expect(find.text('Words to go over'), findsOneWidget);
          if (run > 1) expect(find.text('New best!'), findsOneWidget);
          if (run < runs) {
            await tester.ensureVisible(find.text('Play again'));
            await tester.tap(find.text('Play again'));
          }
        }
        match.stop();
      },
    );
  }
}
