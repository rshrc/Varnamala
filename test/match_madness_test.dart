import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:streaming_shared_preferences/streaming_shared_preferences.dart';
import 'package:words625/application/audio_controller.dart';
import 'package:words625/application/match_provider.dart';
import 'package:words625/core/enums.dart';
import 'package:words625/di/injection.dart';
import 'package:words625/domain/match/learned_word.dart';
import 'package:words625/service/locator.dart';
import 'package:words625/service/speech_service.dart';
import 'package:words625/views/match/components/match_board.dart';
import 'package:words625/views/match/components/match_tile.dart';
import 'package:words625/views/theme.dart';

class _SilentAudio implements AudioController {
  final actions = <String>[];

  @override
  Future<void> playMayaAction(String action) async => actions.add(action);

  @override
  void prepare({int consecutive = 1}) {}

  @override
  dynamic noSuchMethod(Invocation invocation) => Future<void>.value();
}

/// Notes what would be read aloud, and reads nothing.
class _ListeningSpeech implements SpeechService {
  final spoken = <String>[];

  @override
  Future<void> speak(
    String text, {
    TargetLanguage? language,
    SpeechPace pace = SpeechPace.normal,
    SpeechTone tone = SpeechTone.plain,
    SpeechCasting? casting,
    bool waitUntilSpoken = false,
  }) async => spoken.add(text);

  /// Words with a script can be heard; the rest only have Latin letters.
  @override
  Future<bool> canSay(
    String text,
    TargetLanguage language, {
    String? script,
  }) async => script != null;

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

/// Twelve words from a learner's first lessons, half with their script.
final _words = [
  for (final (index, (word, meaning, script)) in const [
    ('neeru', 'water', 'ನೀರು'),
    ('haalu', 'milk', 'ಹಾಲು'),
    ('akki', 'rice', 'ಅಕ್ಕಿ'),
    ('mane', 'house', 'ಮನೆ'),
    ('amma', 'mother', 'ಅಮ್ಮ'),
    ('appa', 'father', 'ಅಪ್ಪ'),
    ('hesaru', 'name', null),
    ('nanna', 'my', null),
    ('nimma', 'your', null),
    ('elli', 'where', null),
    ('yaaru', 'who', null),
    ('dodda', 'big', null),
  ].indexed)
    LearnedWord(word: word, meaning: meaning, script: script, step: index),
];

void main() {
  late MatchProvider match;
  late _SilentAudio audio;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    getIt.registerSingleton<AppPrefs>(
      AppPrefs(await StreamingSharedPreferences.instance),
    );
    audio = _SilentAudio();
    match = MatchProvider(audio);
    await match.prepareWith(_words, TargetLanguage.kannada);
    match.start(MatchMode.words);
  });

  tearDown(() async {
    match.dispose();
    await getIt.reset();
  });

  testWidgets('one ignition per combo and one XP cue at the end', (
    tester,
  ) async {
    match.start(MatchMode.words);
    for (final prompt in match.prompts.take(4).toList()) {
      match
        ..selectPrompt(prompt)
        ..selectAnswer(match.pairsInPlay[prompt]!);
    }
    expect(audio.actions, ['fire']);
    await tester.pump(Duration(seconds: match.secondsRemaining + 1));
    expect(audio.actions, ['fire', 'xp_spin']);
    match.stop();
  });

  testWidgets('a quick tap after a match is not judged against it', (
    tester,
  ) async {
    final [first, second, ...] = match.prompts;
    match
      ..selectPrompt(first)
      ..selectAnswer(match.pairsInPlay[first]!)
      // Before the matched tiles have left the board.
      ..selectPrompt(second);

    expect(match.secondsRemaining, MatchProvider.startingSeconds);
    expect(match.missedPair, isNull);
    expect(match.selectedPrompt, second);

    match.selectAnswer(match.pairsInPlay[second]!);
    expect(match.totalMatches, 2);
    await tester.pump(const Duration(milliseconds: 500));
    expect(match.prompts, hasLength(MatchProvider.boardSize));
  });

  testWidgets('a wrong pair costs time and clears itself', (tester) async {
    final [first, second, ...] = match.prompts;
    match
      ..selectPrompt(first)
      ..selectAnswer(match.pairsInPlay[second]!);

    expect(
      match.secondsRemaining,
      MatchProvider.startingSeconds - MatchProvider.missPenaltySeconds,
    );
    expect(match.missedPair?.prompt, first);
    await tester.pump(const Duration(milliseconds: 500));
    expect(match.missedPair, isNull);
  });

  testWidgets(
    'in Letter Match a tapped letter is read aloud, its sound is not',
    (tester) async {
      final speech = _ListeningSpeech();
      getIt.registerSingleton<SpeechService>(speech);
      match.start(MatchMode.alphabet);

      match.selectPrompt(match.prompts.first);
      expect(speech.spoken, isEmpty);

      final letter = match.answers.first;
      match.selectAnswer(letter);
      expect(speech.spoken, [letter]);
      await tester.pump(const Duration(milliseconds: 500));
      // Started inside the test's fake clock, so stopped inside it too.
      match.stop();
    },
  );

  testWidgets('in Word Match a word is read aloud only if it can be heard', (
    tester,
  ) async {
    final speech = _ListeningSpeech();
    getIt.registerSingleton<SpeechService>(speech);
    await tester.runAsync(
      () => match.prepareWith(_words, TargetLanguage.kannada),
    );
    match.start(MatchMode.words);

    final heard = match.answers.where(match.canHear).toList();
    final unheard = match.answers.where((word) => !match.canHear(word));
    expect(
      heard,
      everyElement(isIn(['neeru', 'haalu', 'akki', 'mane', 'amma', 'appa'])),
    );

    for (final word in unheard) {
      match.selectAnswer(word);
      match.selectAnswer(word);
    }
    expect(speech.spoken, isEmpty);
    if (heard.isNotEmpty) {
      match.selectAnswer(heard.first);
      expect(speech.spoken, [heard.first]);
    }
    match.stop();
  });

  testWidgets('a miss says what the tapped word means', (tester) async {
    final [first, second, ...] = match.prompts;
    final tapped = match.pairsInPlay[second]!;
    match
      ..selectPrompt(first)
      ..selectAnswer(tapped);
    expect(match.lastMistake?.word, tapped);
    await tester.pump(const Duration(milliseconds: 500));
    // Still up after the tiles stop shaking, until the next match.
    expect(match.lastMistake?.word, tapped);

    final next = match.prompts.first;
    match
      ..selectPrompt(next)
      ..selectAnswer(match.pairsInPlay[next]!);
    expect(match.lastMistake, isNull);
    await tester.pump(const Duration(milliseconds: 500));
    match.stop();
  });

  testWidgets('five in a row puts time back on the clock', (tester) async {
    for (var i = 0; i < MatchProvider.streakBonusEvery; i++) {
      final prompt = match.prompts.firstWhere(
        (prompt) => !match.matchedPrompts.contains(prompt),
      );
      match
        ..selectPrompt(prompt)
        ..selectAnswer(match.pairsInPlay[prompt]!);
    }
    expect(
      match.secondsRemaining,
      MatchProvider.startingSeconds + MatchProvider.streakBonusSeconds,
    );
    expect(match.timePulse, 1);
    await tester.pump(const Duration(milliseconds: 500));
    match.stop();
  });

  for (final mode in MatchMode.values) {
    testWidgets('a faultless ${mode.title} game still ends', (tester) async {
      match.start(mode);
      var elapsed = Duration.zero;
      // The clock runs out, then the next tick ends the game.
      const limit = Duration(
        seconds:
            MatchProvider.startingSeconds + MatchProvider.maxBonusSeconds + 2,
      );
      while (!match.isGameOver && elapsed <= limit) {
        final prompt = match.prompts.firstWhere(
          (prompt) => !match.matchedPrompts.contains(prompt),
        );
        match
          ..selectPrompt(prompt)
          ..selectAnswer(match.pairsInPlay[prompt]!);
        await tester.pump(const Duration(milliseconds: 500));
        elapsed += const Duration(milliseconds: 500);
      }
      expect(match.isGameOver, isTrue);
      expect(match.bonusSecondsLeft, 0);
      expect(match.totalMatches, greaterThan(100));
      match.stop();
    });
  }

  testWidgets('the board never shows a word without its meaning', (
    tester,
  ) async {
    for (var i = 0; i < 30; i++) {
      final prompt = match.prompts.first;
      match
        ..selectPrompt(prompt)
        ..selectAnswer(match.pairsInPlay[prompt]!);
      await tester.pump(const Duration(milliseconds: 500));
      expect(match.prompts.toSet(), match.pairsInPlay.keys.toSet());
      expect(match.answers.toSet(), match.pairsInPlay.values.toSet());
      expect(match.answers, hasLength(MatchProvider.boardSize));
    }
    match.stop();
  });

  testWidgets('the clock stops when the learner leaves', (tester) async {
    match.stop();
    await tester.pump(const Duration(seconds: 5));
    expect(match.secondsRemaining, MatchProvider.startingSeconds);
  });

  for (final size in const [
    Size(320, 568),
    Size(400, 740),
    Size(740, 400),
    Size(1280, 800),
  ]) {
    testWidgets('the whole board fits in ${size.width}x${size.height}', (
      tester,
    ) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          theme: buildAppTheme(paletteById('lagoon'), Brightness.light),
          home: Scaffold(
            body: SafeArea(child: MatchBoard(match: match)),
          ),
        ),
      );
      await tester.pump(const Duration(seconds: 1));

      expect(tester.takeException(), isNull);
      expect(
        find.byType(MatchTile).hitTestable(),
        findsNWidgets(MatchProvider.boardSize * 2),
      );
      match.stop();
    });
  }
}
