// Project imports:
import 'package:words625/application/lesson/interactive_course_progress.dart';
import 'package:words625/core/answer_similarity.dart';
import 'package:words625/core/text_normalization.dart';
import 'package:words625/courses/concept_catalogue.dart';
import 'package:words625/courses/match/match_meaning.dart';
import 'package:words625/courses/word_dictionary.dart';
import 'package:words625/domain/course/course.dart';
import 'package:words625/domain/match/learned_word.dart';

/// The words a learner has met on their path, for Match Madness.
///
/// Matching used to draw from the whole dictionary, so a learner on their
/// second lesson was asked about words three courses away, and loanwords
/// spelled the way they are said (*paas*, *saar*, *mobile*) put English in
/// both columns. Now a word qualifies only if a level the learner has reached
/// uses it:
///
/// - every level of a finished course;
/// - the finished levels of any course in progress, and the level they are on;
/// - the current level of the first unfinished course, even before it starts,
///   so Match can be the first place a word is met.
///
/// A learner with fewer than [minimum] words is topped up from the levels
/// just ahead, marked [LearnedWord.isPreview], so the first game still has a
/// board.
class LearnedWords {
  LearnedWords._({
    required this.dictionary,
    required this.concepts,
    required this.scripts,
    required this.romanized,
    required this.spellings,
  });

  static const int minimum = 12;

  final Map<String, String> dictionary;
  final Map<String, Concept> concepts;
  final Map<String, dynamic> scripts;

  /// Whether the course writes the language in a romanization (the Indian
  /// courses) rather than its own Latin spelling. Loanwords are judged more
  /// strictly there ([looksLikeItsGloss]).
  final bool romanized;

  /// How a word is written inside a sentence, where that differs from its
  /// lower-case key: German nouns.
  final Map<String, String> spellings;

  final Map<String, LearnedWord> _words = {};

  static List<LearnedWord> fromPath({
    required List<Course> courses,
    required List<InteractiveCourseProgressSnapshot> progress,
    required Map<String, String> dictionary,
    Map<String, Concept> concepts = const {},
    Map<String, dynamic> scripts = const {},
    bool romanized = true,
    int minimum = LearnedWords.minimum,
  }) {
    final builder = LearnedWords._(
      dictionary: dictionary,
      concepts: concepts,
      scripts: scripts,
      romanized: romanized,
      spellings: romanized ? const {} : _spellingsIn(courses),
    );
    final current = progress.indexWhere((course) => !course.isComplete);
    final ahead = <(Level, int)>[];

    var step = 0;
    for (var index = 0; index < courses.length; index++) {
      final levels = courses[index].levels ?? const <Level>[];
      final reached = index < progress.length
          ? _levelsReached(progress[index], isCurrent: index == current)
          : 0;
      for (var level = 0; level < levels.length; level++) {
        if (level < reached) {
          builder._collect(levels[level], step);
        } else if (index >= current && current >= 0) {
          ahead.add((levels[level], step));
        }
        step++;
      }
    }

    for (final (level, levelStep) in ahead) {
      if (builder._words.length >= minimum) break;
      builder._collect(level, levelStep, isPreview: true);
    }
    return builder._words.values.toList(growable: false);
  }

  static int _levelsReached(
    InteractiveCourseProgressSnapshot course, {
    required bool isCurrent,
  }) {
    if (course.isComplete) return course.totalUnits;
    final started = course.completedUnits > 0 || course.stageIndex > 0;
    final onIt = isCurrent || course.stageIndex > 0;
    if (!started && !isCurrent) return 0;
    return (course.completedUnits + (onIt ? 1 : 0)).clamp(0, course.totalUnits);
  }

  void _collect(Level level, int step, {bool isPreview = false}) {
    void add(String raw, {String? gloss, Concept? concept}) {
      final word = normalizeWord(raw);
      if (_words.containsKey(word)) return;
      final meaning = _meaningOf(
        word,
        gloss ?? dictionary[word] ?? concept?.label,
      );
      if (meaning == null) return;
      if (_isVariant(word, meaning)) return;
      final written = concept != null ? _trimmed(raw) : spellings[word];
      _words[word] = LearnedWord(
        word: word,
        meaning: meaning,
        step: step,
        script: scripts[word] as String?,
        spelling: written == null || written == word ? null : written,
        art: concept?.art,
        isPreview: isPreview,
      );
    }

    for (final vocabulary in level.words ?? const []) {
      final concept = concepts[vocabulary.concept];
      add(vocabulary.word, gloss: vocabulary.gloss, concept: concept);
    }
    for (final text in _targetTexts(level)) {
      _tokens(text).forEach(add);
    }
  }

  /// The text of a level written in the language itself: each sentence, and
  /// the replies a multiple-choice question offers (a translation question
  /// offers English).
  static Iterable<String> _targetTexts(Level level) sync* {
    for (final question in level.questions ?? const []) {
      if (question.sentenceIsTargetLanguage != false) {
        yield question.sentence ?? '';
      }
      if (question.type == 'multiple_choice') {
        yield* question.options ?? const <String>[];
      }
    }
  }

  static Iterable<String> _tokens(String? text) =>
      (text ?? '').split(RegExp(r'\s+')).where((token) => token.isNotEmpty);

  static String _trimmed(String token) => token
      .replaceAll(RegExp(r'^[^\p{L}\p{M}\p{N}]+', unicode: true), '')
      .replaceAll(RegExp(r'[^\p{L}\p{M}\p{N}]+$', unicode: true), '');

  /// How each word is most often written in the middle of a sentence, where
  /// a capital means something. At the start of one it means nothing, so
  /// *Ich* there does not make *ich* a noun.
  static Map<String, String> _spellingsIn(List<Course> courses) {
    final seen = <String, Map<String, int>>{};
    for (final course in courses) {
      for (final level in course.levels ?? const <Level>[]) {
        for (final text in _targetTexts(level)) {
          var sentenceStart = true;
          for (final token in _tokens(text)) {
            final written = _trimmed(token);
            if (written.isNotEmpty && !sentenceStart) {
              final counts = seen.putIfAbsent(normalizeWord(written), () => {});
              counts[written] = (counts[written] ?? 0) + 1;
            }
            sentenceStart = RegExp(r'[.!?:]["»”]?$').hasMatch(token);
          }
        }
      }
    }
    return {
      for (final MapEntry(key: word, value: counts) in seen.entries)
        word: counts.entries.reduce((a, b) => a.value >= b.value ? a : b).key,
    };
  }

  /// The tile meaning for [word], or null when the pair would teach nothing:
  /// a letter, a number, the learner's own name, or a loanword beside its
  /// English.
  String? _meaningOf(String word, String? gloss) {
    if (gloss == null || word.length < 2) return null;
    // A number, or English with a suffix on it (*park-ge*).
    if (word.contains(RegExp('[0-9-]'))) return null;
    if (gloss.trim().toLowerCase() == 'your name') return null;
    if (looksLikeItsGloss(word, gloss, romanized: romanized)) return null;
    final meaning = matchMeaning(gloss);
    if (meaning == null || meaning.toLowerCase() == word) return null;
    return meaning;
  }

  /// A second spelling of a word already in, such as *aadre* beside *aadare*,
  /// both "but". Two of them would be the same pair twice.
  bool _isVariant(String word, String meaning) {
    final key = romanizationKey(word);
    final lower = meaning.toLowerCase();
    return _words.values.any(
      (other) =>
          other.meaning.toLowerCase() == lower &&
          levenshtein(romanizationKey(other.word), key) <= 2,
    );
  }
}
