// Dart imports:
import 'dart:math';

// Project imports:
import 'package:words625/application/match/match_memory.dart';
import 'package:words625/domain/match/learned_word.dart';
import 'package:words625/domain/match/word_memory.dart';

/// Which word comes onto the board next, and what a run teaches.
///
/// A run is endless, so the deck never runs out: a matched word goes back in
/// with its memory updated. What it draws is weighted towards what needs work:
///
/// - a word missed this run comes back [comeBackAfter] draws later, before
///   anything else, so the learner sees it again while the mistake is fresh;
/// - words missed before (tricky) and words still being learned come round
///   most, mastered ones least;
/// - new words come in at most [maxNewOnBoard] at a time, the most recently
///   learned first, so a board is never all strangers.
class MatchDeck {
  MatchDeck({
    required List<LearnedWord> words,
    required this.memory,
    Random? random,
  }) : words = List.unmodifiable(words),
       _random = random ?? Random(),
       run = memory.runs + 1,
       _byWord = {for (final word in words) word.word: word};

  static const int maxNewOnBoard = 2;
  static const int comeBackAfter = 3;

  /// A word just drawn stays off the board for this many draws, so the same
  /// pair does not come straight back.
  static const int keepAway = 4;

  final List<LearnedWord> words;
  final MatchMemory memory;
  final int run;
  final Random _random;
  final Map<String, LearnedWord> _byWord;

  int _draws = 0;
  final Map<String, int> _due = {};
  final Map<String, int> _drawnAt = {};
  final List<String> _recent = [];
  final Set<String> _stumbled = {};
  final Set<String> _demoted = {};
  final Set<String> _promoted = {};
  final Set<String> _newlyMastered = {};
  final List<String> _missed = [];

  // ---- drawing ------------------------------------------------------------

  /// The next word for the board, or null when every word is already on it.
  /// A word never shares the board with another of the same meaning: two
  /// "but" tiles would leave no right answer.
  LearnedWord? draw(Iterable<LearnedWord> onBoard) {
    _draws++;
    final boardWords = {for (final word in onBoard) word.word};
    final boardMeanings = {
      for (final word in onBoard) word.meaning.toLowerCase(),
    };
    bool free(LearnedWord word) =>
        !boardWords.contains(word.word) &&
        !boardMeanings.contains(word.meaning.toLowerCase());

    final due = _due.entries.toList()
      ..sort((a, b) => a.value.compareTo(b.value));
    for (final entry in due) {
      if (entry.value > _draws) break;
      final word = _byWord[entry.key];
      if (word == null || !free(word)) continue;
      _due.remove(entry.key);
      return _take(word);
    }

    final open = words.where(free).toList();
    if (open.isEmpty) return null;
    final rested = open.where((word) => !_recent.contains(word.word)).toList();
    final pool = rested.isEmpty ? open : rested;

    final newOnBoard = onBoard.where((word) => isNew(word)).length;
    final fresh = <LearnedWord>[];
    final tricky = <LearnedWord>[];
    final learning = <LearnedWord>[];
    final mastered = <LearnedWord>[];
    for (final word in pool) {
      final known = memory.of(word.word);
      (known.isNew
              ? fresh
              : known.isTricky
              ? tricky
              : known.isMastered
              ? mastered
              : learning)
          .add(word);
    }

    final buckets = [
      (4, tricky),
      (3, learning),
      (newOnBoard < maxNewOnBoard ? 2 : 0, fresh),
      (1, mastered),
    ].where((bucket) => bucket.$1 > 0 && bucket.$2.isNotEmpty).toList();
    // Only new words left, and the board already has its share of them:
    // better a third stranger than an empty slot.
    if (buckets.isEmpty) return _take(_pick(fresh, newest: true));

    var roll = _random.nextInt(
      buckets.fold(0, (total, bucket) => total + bucket.$1),
    );
    for (final (weight, bucket) in buckets) {
      if (roll < weight) {
        return _take(_pick(bucket, newest: identical(bucket, fresh)));
      }
      roll -= weight;
    }
    return _take(_pick(buckets.last.$2, newest: false));
  }

  /// New words most recently learned first (previews last); known words the
  /// longest unseen first, across runs and then within this one, so the whole
  /// bucket comes round rather than its first few. A little chance among the
  /// front few keeps two runs from dealing alike.
  LearnedWord _pick(List<LearnedWord> bucket, {required bool newest}) {
    final ordered = [...bucket]
      ..sort(
        newest
            ? (a, b) => a.isPreview != b.isPreview
                  ? (a.isPreview ? 1 : -1)
                  : b.step.compareTo(a.step)
            : (a, b) {
                final byRun = memory
                    .of(a.word)
                    .lastRun
                    .compareTo(memory.of(b.word).lastRun);
                if (byRun != 0) return byRun;
                return (_drawnAt[a.word] ?? -1).compareTo(
                  _drawnAt[b.word] ?? -1,
                );
              },
      );
    return ordered[_random.nextInt(min(3, ordered.length))];
  }

  LearnedWord _take(LearnedWord word) {
    _drawnAt[word.word] = _draws;
    _recent.add(word.word);
    if (_recent.length > keepAway) _recent.removeAt(0);
    return word;
  }

  // ---- learning -----------------------------------------------------------

  /// Never matched in any run before.
  bool isNew(LearnedWord word) => memory.of(word.word).isNew;

  /// Matched. A clean match (no miss on it while it was on the board) moves
  /// the word up a box, once a run however often it comes round; one that was
  /// missed first comes back soon.
  void matched(LearnedWord word) {
    final known = memory.of(word.word);
    final clean = !_stumbled.remove(word.word);
    var box = known.box;
    if (clean && !_demoted.contains(word.word) && _promoted.add(word.word)) {
      box = min(WordMemory.topBox, box + 1);
    }
    if (!clean) _due[word.word] = _draws + comeBackAfter;
    final now = known.copyWith(box: box, seen: known.seen + 1, lastRun: run);
    memory.put(word.word, now);
    if (!known.isMastered && now.isMastered) _newlyMastered.add(word.word);
  }

  /// Part of a wrong pair: either the meaning the learner picked or the word
  /// they put with it. Counts once for each time the word is on the board.
  void missed(LearnedWord word) {
    if (!_stumbled.add(word.word)) return;
    if (!_missed.contains(word.word)) _missed.add(word.word);
    // A word missed this run has not earned its box back this run.
    _promoted.remove(word.word);
    final known = memory.of(word.word);
    final box = _demoted.add(word.word) ? max(0, known.box - 1) : known.box;
    final now = known.copyWith(box: box, misses: known.misses + 1);
    memory.put(word.word, now);
    if (!now.isMastered) _newlyMastered.remove(word.word);
  }

  // ---- the run, summed up ---------------------------------------------------

  /// Words missed this run, in the order they were first missed.
  List<LearnedWord> get toPractise => [
    for (final word in _missed) ?_byWord[word],
  ];

  /// Words that moved up a box this run.
  int get strongerCount => _promoted.length;

  /// Words that reached mastered this run.
  int get newlyMasteredCount => _newlyMastered.length;

  int get masteredCount =>
      words.where((word) => memory.of(word.word).isMastered).length;

  /// Seen before and not yet mastered: what a run will go over.
  int get reviewCount => words.where((word) {
    final known = memory.of(word.word);
    return !known.isNew && !known.isMastered;
  }).length;

  /// Ends the run and writes the memory down.
  Future<void> finish() {
    memory.runs = run;
    return memory.save();
  }
}
