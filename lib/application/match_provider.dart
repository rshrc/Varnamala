// Dart imports:
import 'dart:async';
import 'dart:math';

// Flutter imports:
import 'package:flutter/foundation.dart';

// Package imports:
import 'package:injectable/injectable.dart';

// Project imports:
import 'package:words625/application/audio_controller.dart';
import 'package:words625/application/match/match_deck.dart';
import 'package:words625/application/match/match_memory.dart';
import 'package:words625/core/enums.dart';
import 'package:words625/core/extensions.dart';
import 'package:words625/core/logger.dart';
import 'package:words625/courses/alphabets/resource.dart';
import 'package:words625/courses/match/learned_words_loader.dart';
import 'package:words625/di/injection.dart';
import 'package:words625/domain/match/learned_word.dart';
import 'package:words625/domain/match/word_memory.dart';
import 'package:words625/service/locator.dart';
import 'package:words625/service/speech_service.dart';

/// What the learner is matching.
enum MatchMode {
  /// English meaning against a word from the learner's own lessons.
  words,

  /// Romanized sound against the letter in the language's own script.
  alphabet;

  String get title => this == MatchMode.words ? 'Word Match' : 'Letter Match';

  String get blurb => this == MatchMode.words
      ? 'Pair each word with its meaning.'
      : 'Pair each letter with its sound.';
}

/// One thing to match: a prompt on the left, its answer on the right.
@immutable
class MatchPair {
  const MatchPair(this.prompt, this.answer);

  final String prompt;
  final String answer;
}

@injectable
class MatchProvider extends ChangeNotifier {
  MatchProvider(this._audioController);

  final AudioController _audioController;
  final Random _random = Random();

  // ---- tuning -------------------------------------------------------------

  /// Pairs visible at once. Small enough to scan without scrolling.
  static const int boardSize = 6;

  /// Matches needed to clear a round and bank more time.
  static const int matchesPerRound = 8;

  static const int startingSeconds = 60;

  /// A wrong pair costs time — the pressure is what makes it a game.
  static const int missPenaltySeconds = 3;

  /// Time for clearing a round, shrinking as rounds go by.
  int get _roundBonusSeconds => max(5, 18 - (round * 2));

  /// All the time a game can win back, rounds and streaks together. The
  /// clock never stops ticking, so no game outlasts [startingSeconds] plus
  /// this, however fast and faultless the player: every game ends.
  static const int maxBonusSeconds = 60;

  /// Of [maxBonusSeconds], what this game has still to give.
  int bonusSecondsLeft = maxBonusSeconds;

  /// Seconds the last round clear or streak actually added; 0 once the
  /// allowance is spent.
  int lastBonusSeconds = 0;

  /// Adds up to [seconds] to the clock, within what is left of the allowance,
  /// and returns what it added.
  int _bonus(int seconds) {
    final given = min(seconds, bonusSecondsLeft);
    bonusSecondsLeft -= given;
    secondsRemaining += given;
    lastBonusSeconds = given;
    return given;
  }

  /// Every [streakBonusEvery] matches in a row puts [streakBonusSeconds] back
  /// on the clock: a run is extended by knowing the words, not only by speed.
  static const int streakBonusEvery = 5;
  static const int streakBonusSeconds = 2;

  /// How many letters are in play. Widens each round, which pulls in the
  /// later letters without ever dropping the first ones.
  int get _poolSize => min(_letters.length, 24 + (round * 18));

  // ---- words ----------------------------------------------------------------

  TargetLanguage? _preparedLanguage;
  List<LearnedWord> _learned = const [];
  MatchMemory? _memory;
  Set<String> _speakable = const {};

  /// Whether [prepare] has read the learner's words.
  bool wordsLoaded = false;

  /// Words from the learner's lessons that Word Match can ask about.
  int get learnedCount => _learned.length;

  /// Of those, the ones matched before and not yet mastered.
  int get reviewCount => _learned.where((word) {
    final known = _memoryOf(word);
    return !known.isNew && !known.isMastered;
  }).length;

  int get masteredCount =>
      _learned.where((word) => _memoryOf(word).isMastered).length;

  /// Matched at least once, mastered or not.
  int get seenCount => _learned.where((word) => !_memoryOf(word).isNew).length;

  /// This language's best Word Match score.
  int get bestScore => _memory?.bestScore ?? 0;

  WordMemory _memoryOf(LearnedWord word) =>
      _memory?.of(word.word) ?? const WordMemory();

  /// Reads the words of [language]'s path the learner has reached, and what
  /// earlier runs learned about them. Call it before [start].
  Future<void> prepare(TargetLanguage language) async {
    List<LearnedWord> words;
    try {
      words = await loadLearnedWords(language);
    } catch (error, stackTrace) {
      // The picker still opens; Word Match says there is nothing to match.
      logger.e(
        'Match words would not load',
        error: error,
        stackTrace: stackTrace,
      );
      words = const [];
    }
    await prepareWith(words, language);
  }

  /// [prepare], with the words already in hand.
  Future<void> prepareWith(
    List<LearnedWord> words,
    TargetLanguage language,
  ) async {
    _preparedLanguage = language;
    _learned = words;
    _memory = MatchMemory.load(language);
    wordsLoaded = true;
    notifyListeners();

    final speech = _speech;
    if (speech == null) return;
    speech.prepare(language);
    final heard = await Future.wait([
      for (final word in words)
        speech.canSay(word.shown, language, script: word.script),
    ]);
    _speakable = {
      for (var i = 0; i < words.length; i++)
        if (heard[i]) words[i].word,
    };
  }

  // ---- state --------------------------------------------------------------

  MatchMode mode = MatchMode.words;

  List<String> prompts = [];
  List<String> answers = [];
  Map<String, String> pairsInPlay = {};
  Set<String> matchedPrompts = {};
  Set<String> matchedAnswers = {};

  String? selectedPrompt;
  String? selectedAnswer;

  /// The wrong pair just tried, held for a moment so its tiles can say so.
  MatchPair? missedPair;

  /// The word put in the last wrong pair, kept until the next match so the
  /// coach can say what it really means.
  LearnedWord? lastMistake;

  int secondsRemaining = startingSeconds;
  int score = 0;
  int round = 0;
  int combo = 0;
  int bestCombo = 0;
  int matchesThisRound = 0;
  int totalMatches = 0;
  bool isGameOver = false;
  bool isReady = false;

  /// Bumped so the view can fire a one-shot effect without us holding widgets.
  int matchPulse = 0;
  int missPulse = 0;
  int roundPulse = 0;

  int timePulse = 0;

  /// Points the last match was worth, for the floating score.
  int lastMatchPoints = 0;

  /// Whether the run that just ended beat this language's best.
  bool isNewBest = false;

  /// Word Match's deck for this run.
  MatchDeck? _deck;

  /// The words on the board, by the tile that shows them.
  final Map<String, LearnedWord> _onBoard = {};

  List<MatchPair> _letters = const [];
  bool _finished = false;
  Timer? _timer;

  /// Goes up with every game, so a tile still leaving the board when the game
  /// ends cannot touch the next one.
  int _game = 0;

  /// Every third match in a row raises the multiplier, up to 5x.
  int get multiplier => min(5, 1 + (combo ~/ 3));

  bool get isRunningLow => secondsRemaining <= 10;

  // ---- lifecycle ----------------------------------------------------------

  void start(MatchMode mode) {
    _audioController.prepare();
    _audioController.prepareMayaAction('fire');
    this.mode = mode;
    _game++;
    _onBoard.clear();
    _finished = false;
    isNewBest = false;
    if (mode == MatchMode.words) {
      _deck = MatchDeck(
        words: _learned,
        memory: _memory ??= MatchMemory.empty(_language),
      );
    } else {
      _deck = null;
      _letters = _alphabetDeck();
    }

    prompts = [];
    answers = [];
    pairsInPlay = {};
    matchedPrompts = {};
    matchedAnswers = {};
    selectedPrompt = null;
    selectedAnswer = null;
    missedPair = null;
    lastMistake = null;
    secondsRemaining = startingSeconds;
    bonusSecondsLeft = maxBonusSeconds;
    lastBonusSeconds = 0;
    score = 0;
    round = 0;
    combo = 0;
    bestCombo = 0;
    matchesThisRound = 0;
    totalMatches = 0;
    isGameOver = false;
    isReady =
        (mode == MatchMode.words ? _learned.length : _letters.length) >=
        boardSize;

    if (mode == MatchMode.alphabet) _speech?.prepare(_language);
    if (isReady) _dealBoard();
    notifyListeners();
    if (isReady) _startTimer();
  }

  /// Leaves the game. Without this the clock kept running behind other screens.
  void stop() {
    _timer?.cancel();
    _game++;
    _finishRun();
  }

  @override
  void dispose() {
    stop();
    super.dispose();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (secondsRemaining > 0) {
        secondsRemaining--;
        notifyListeners();
      } else {
        _endGame();
      }
    });
  }

  void _endGame() {
    _timer?.cancel();
    isGameOver = true;
    _finishRun();
    if (score > 0) _audioController.playMayaAction('xp_spin');
    notifyListeners();
  }

  /// Writes down what the run taught, once, however it ended.
  void _finishRun() {
    final deck = _deck;
    final memory = _memory;
    if (_finished || deck == null || memory == null) return;
    _finished = true;
    if (totalMatches == 0) return;
    isNewBest = memory.runs > 0 && score > memory.bestScore;
    memory.bestScore = max(memory.bestScore, score);
    unawaited(deck.finish());
  }

  // ---- what the run taught ------------------------------------------------

  /// Words missed this run, to go over on the results screen.
  List<LearnedWord> get toPractise => _deck?.toPractise ?? const [];

  /// Words that moved up a box this run.
  int get strongerCount => _deck?.strongerCount ?? 0;

  /// Words mastered this run.
  int get newlyMasteredCount => _deck?.newlyMasteredCount ?? 0;

  /// The word a tile on the right shows, in Word Match.
  LearnedWord? wordFor(String answer) => _onBoard[answer];

  /// The word whose meaning a tile on the left shows, in Word Match.
  LearnedWord? wordMeaning(String prompt) => switch (pairsInPlay[prompt]) {
    final answer? => _onBoard[answer],
    _ => null,
  };

  /// Not matched in any run before, so the tile can say so. Every word is
  /// new in a learner's very first game, and then the mark would say nothing.
  bool isNewWord(String answer) {
    final word = _onBoard[answer];
    final deck = _deck;
    if (word == null || deck == null || (_memory?.runs ?? 0) == 0) {
      return false;
    }
    return deck.isNew(word);
  }

  /// Whether tapping this word reads it aloud.
  bool canHear(String answer) => _speakable.contains(answer);

  /// Reads [word] aloud, if it can be heard (the results screen's list).
  void say(LearnedWord word) {
    if (canHear(word.word)) _speech?.speak(word.shown, language: _language);
  }

  // ---- play ---------------------------------------------------------------

  void selectPrompt(String prompt) {
    // A tile still shrinking off the board is not a choice any more.
    if (isGameOver || !prompts.contains(prompt)) return;
    if (matchedPrompts.contains(prompt)) return;
    selectedPrompt = selectedPrompt == prompt ? null : prompt;
    _resolve();
  }

  void selectAnswer(String answer) {
    if (isGameOver || !answers.contains(answer)) return;
    if (matchedAnswers.contains(answer)) return;
    // Synchronously, inside the tap: iPhone Safari plays a recording only
    // when it starts there.
    if (mode == MatchMode.alphabet || canHear(answer)) {
      _speech?.speak(_onBoard[answer]?.shown ?? answer, language: _language);
    }
    selectedAnswer = selectedAnswer == answer ? null : answer;
    _resolve();
  }

  Future<void> _resolve() async {
    final prompt = selectedPrompt;
    final answer = selectedAnswer;
    if (prompt == null || answer == null) {
      notifyListeners();
      return;
    }

    // Free the selection straight away. While it was held for the length of
    // the animation, a quick player's next tap was judged against the pair
    // they had just finished, and cost them time.
    selectedPrompt = null;
    selectedAnswer = null;
    final game = _game;

    if (pairsInPlay[prompt] == answer) {
      combo++;
      bestCombo = max(bestCombo, combo);
      lastMatchPoints = 10 * multiplier;
      score += lastMatchPoints;
      matchesThisRound++;
      totalMatches++;
      matchPulse++;
      missedPair = null;
      lastMistake = null;
      matchedPrompts.add(prompt);
      matchedAnswers.add(answer);
      if (_onBoard[answer] case final word?) _deck?.matched(word);
      if (combo % streakBonusEvery == 0 && _bonus(streakBonusSeconds) > 0) {
        timePulse++;
      }
      if (matchesThisRound >= matchesPerRound) _clearRound();
      // The coach ignites once when the first multiplier starts.
      if (combo == 3 && !isRunningLow) {
        _audioController.playMayaAction('fire');
      } else {
        _audioController.playCorrect();
      }
      notifyListeners();

      // Hold the green "got it" state long enough to register before the tile
      // animates out and its replacement animates in.
      await Future<void>.delayed(const Duration(milliseconds: 420));
      if (game != _game) return;

      matchedPrompts.remove(prompt);
      matchedAnswers.remove(answer);
      _replace(prompt, answer);
      notifyListeners();
    } else {
      final missed = missedPair = MatchPair(prompt, answer);
      // Both are in doubt: the meaning that was picked, and the word that
      // was put with it.
      for (final word in [_onBoard[pairsInPlay[prompt]], _onBoard[answer]]) {
        if (word != null) _deck?.missed(word);
      }
      lastMistake = _onBoard[answer];
      combo = 0;
      missPulse++;
      secondsRemaining = max(0, secondsRemaining - missPenaltySeconds);
      _audioController.playRetry();
      notifyListeners();

      await Future<void>.delayed(const Duration(milliseconds: 420));
      if (game != _game) return;
      if (identical(missedPair, missed)) missedPair = null;
      if (secondsRemaining == 0) {
        _endGame();
      } else {
        notifyListeners();
      }
    }
  }

  void _clearRound() {
    _bonus(_roundBonusSeconds);
    round++;
    matchesThisRound = 0;
    roundPulse++;
  }

  // ---- board --------------------------------------------------------------

  void _dealBoard() {
    pairsInPlay = {};
    for (var i = 0; i < boardSize; i++) {
      final pair = _drawPair();
      if (pair == null) break;
      pairsInPlay[pair.prompt] = pair.answer;
    }
    prompts = pairsInPlay.keys.toList()..shuffle(_random);
    answers = pairsInPlay.values.toList()..shuffle(_random);
    _warmLetters();
  }

  /// Swaps the cleared pair out **in place**.
  ///
  /// Reshuffling both columns after every match would move all twelve tiles, so
  /// nothing could animate and the learner would lose their place mid-scan.
  /// Only the two cleared slots change; the rest hold still.
  void _replace(String prompt, String answer) {
    final promptSlot = prompts.indexOf(prompt);
    final answerSlot = answers.indexOf(answer);
    pairsInPlay.remove(prompt);
    _onBoard.remove(answer);

    final pair = _drawPair();
    if (pair == null) {
      if (promptSlot >= 0) prompts.removeAt(promptSlot);
      if (answerSlot >= 0) answers.removeAt(answerSlot);
      return;
    }

    pairsInPlay[pair.prompt] = pair.answer;
    if (promptSlot >= 0) prompts[promptSlot] = pair.prompt;
    if (answerSlot >= 0) answers[answerSlot] = pair.answer;

    // The columns were dealt independently, so a replacement normally lands on
    // two different rows. When it does not, the new pair would sit side by side
    // and give itself away — so bump it to another row: never the word the
    // learner has picked, which would move out from under their next tap.
    final others = [
      for (var slot = 0; slot < answers.length; slot++)
        if (slot != answerSlot && answers[slot] != selectedAnswer) slot,
    ];
    if (promptSlot == answerSlot && others.isNotEmpty) {
      final other = others[_random.nextInt(others.length)];
      final swapped = answers[other];
      answers[other] = answers[answerSlot];
      answers[answerSlot] = swapped;
    }
    _warmLetters();
  }

  // ---- letter sounds ------------------------------------------------------

  /// Reads a tapped letter aloud in Letter Match: the recording from the
  /// language's Cloudflare site (`course_audio/<language>/alphabet.yaml`),
  /// or the device voice where there is none. Only the letters speak; the
  /// romanized sounds on the left are what the learner already knows.
  SpeechService? get _speech =>
      getIt.isRegistered<SpeechService>() ? getIt<SpeechService>() : null;

  /// Fetches the recordings on the board ahead of their taps.
  void _warmLetters() {
    final heard = mode == MatchMode.alphabet ? answers : answers.where(canHear);
    _speech?.prepareWords(_language, heard);
  }

  /// The next pair: Word Match asks its deck, Letter Match draws from the
  /// front of the alphabet, within a window that widens as the run goes on.
  MatchPair? _drawPair() {
    if (_deck case final deck?) {
      final word = deck.draw(_onBoard.values);
      if (word == null) return null;
      _onBoard[word.word] = word;
      return MatchPair(word.meaning, word.word);
    }
    final pool = _letters
        .take(_poolSize)
        .where((pair) {
          return !pairsInPlay.containsKey(pair.prompt) &&
              !pairsInPlay.containsValue(pair.answer);
        })
        .toList(growable: false);

    if (pool.isEmpty) return null;
    return pool[_random.nextInt(pool.length)];
  }

  // ---- decks --------------------------------------------------------------

  TargetLanguage get _language =>
      _preparedLanguage ??
      getIt<AppPrefs>().currentLanguage.getValue().getEnumValue();

  /// Letters in teaching order, which is already easiest-first. Sounds shared by
  /// more than one letter are dropped — with two tiles reading "ta" there would
  /// be no right answer.
  List<MatchPair> _alphabetDeck() {
    final sounds = getLanguageSounds(_language);
    final bySound = <String, String>{};
    final ambiguous = <String>{};

    for (final entry in sounds.entries) {
      final sound = entry.value.trim();
      if (sound.isEmpty || sound.contains('(')) continue;
      if (bySound.containsKey(sound)) {
        ambiguous.add(sound);
        continue;
      }
      bySound[sound] = entry.key;
    }
    for (final sound in ambiguous) {
      bySound.remove(sound);
    }

    // Prompt is the sound, answer is the letter — the same shape as word mode,
    // where the left column is what you already know and the right column is
    // the language you are learning.
    return [
      for (final entry in bySound.entries) MatchPair(entry.key, entry.value),
    ];
  }
}
