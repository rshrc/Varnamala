// Dart imports:
import 'dart:math' as math;

// Project imports:
import 'package:words625/core/answer_similarity.dart';
import 'package:words625/courses/course_repository.dart';
import 'package:words625/courses/courses.dart';

/// English gloss for a word as it appears inside a lesson sentence, or `null`
/// when the language's dictionary has no entry for it.
///
/// Synchronous by design: lesson text builds a tappable span per word, and the
/// dictionary is already warm because [CourseRepository] loads it alongside the
/// course the learner opened.
String? getWordMeaning(String word) =>
    courseRepository.activeDictionary?[normalizeWord(word)];

/// Whether a dictionary entry teaches the learner nothing, because the "gloss"
/// is just the word again.
///
/// Indian languages carry a lot of English: *filter kaapi*, *bus*, *hotel*,
/// *school*. Keeping those in the dictionary is right — a learner reading a
/// sentence may still want the tap-a-word hint. Building an **exercise** out of
/// them is not: asking someone learning Kannada to type "filter", or to match
/// "bus" with "bus", tests nothing about Kannada and reads as a bug.
///
/// So the entry stays for hints, and this predicate keeps it out of generated
/// questions.
bool glossTeachesNothing(String word, String gloss) {
  final subject = normalizeWord(word);
  if (subject.isEmpty) return true;

  for (final alternative in _glossAlternatives(gloss)) {
    if (alternative == subject) return true;
  }
  return false;
}

/// The distinct meanings inside one gloss.
///
/// A gloss may qualify itself ("filter (coffee)"), or offer choices
/// ("tea/chai", "yes, indeed"). Each is compared on its own, so "filter
/// (coffee)" is recognised as the word "filter" wearing a hat.
Iterable<String> _glossAlternatives(String gloss) sync* {
  final withoutQualifiers = gloss.replaceAll(RegExp(r'\([^)]*\)'), ' ');
  for (final part in withoutQualifiers.split(RegExp(r'[,/;]'))) {
    final normalized = normalizeWord(part.trim());
    if (normalized.isNotEmpty) yield normalized;
  }
}

/// Whether a word would read as English beside its own gloss: the word
/// itself ([glossTeachesNothing]), or a loanword spelled the way it is said.
///
/// Stricter than [glossTeachesNothing] on purpose, and used where a pair is
/// shown side by side: in Match Madness *paas* beside "pass", *saar* beside
/// "sir" or *mobile* beside "mobile phone" puts English in both columns and
/// tests nothing. Lessons keep the plain rule, so a cognate such as Hindi
/// *naam* can still be taught in a sentence.
///
/// [romanized] text (the Indian courses) is also held to two more rules,
/// because there English comes in whole and only takes a suffix or a vowel
/// change: *officela* "at the office", *chennaila* "in Chennai", *aappil*
/// "apple", *disembar* "December". A language with its own spelling keeps its
/// cognates: Spanish *familia* is Spanish, not English respelled.
bool looksLikeItsGloss(String word, String gloss, {bool romanized = true}) {
  if (glossTeachesNothing(word, gloss)) return true;
  // English with a suffix on it: Tamil *bill-a*, Kannada *park-ge*.
  final stem = word.split('-').first;
  if (stem != word && stem.isNotEmpty) {
    return looksLikeItsGloss(stem, gloss, romanized: romanized);
  }
  final subject = _soundKey(word);
  final withoutQualifiers = gloss.replaceAll(RegExp(r'\([^)]*\)'), ' ');
  for (final part in withoutQualifiers.split(RegExp(r'[,/;\s-]+'))) {
    final other = _soundKey(part);
    if (other.isEmpty) continue;
    if (romanized && _isLoan(subject, other)) return true;
    // An English plural: *seatlu* "seats", *autolu* "autos".
    if (romanized && other.length > 4 && other.endsWith('s')) {
      if (_isLoan(subject, other.substring(0, other.length - 1))) return true;
    }
    if (other == subject) return true;
    final shorter = math.min(subject.length, other.length);
    final edits = levenshtein(subject, other);
    // One letter apart is a respelling once a word is long enough to be
    // unmistakable. In a three-letter word only a changed vowel is (*saar*
    // and "sir"), because a changed consonant there is usually another word,
    // and only inside the word: Tamil *onnu* is not "one" with its silent e.
    if (shorter >= 4 && edits <= 1) return true;
    if (shorter == 3 &&
        edits == 1 &&
        subject[0] == other[0] &&
        subject[subject.length - 1] == other[other.length - 1] &&
        _consonants(subject) == _consonants(other)) {
      return true;
    }
  }
  return false;
}

/// A word reduced to how it sounds, so English and a romanization of it can
/// be compared: accents off, English spellings folded ([_saidAs]), then the
/// romanization folds ([romanizationKey]).
String _soundKey(String text) => romanizationKey(_saidAs(_plain(text)));

String _plain(String text) => text.toLowerCase().replaceAllMapped(
  RegExp('[àáâãäåèéêëìíîïòóôõöùúûüñçß]'),
  (match) => _unaccented[match[0]]!,
);

const Map<String, String> _unaccented = {
  'à': 'a',
  'á': 'a',
  'â': 'a',
  'ã': 'a',
  'ä': 'a',
  'å': 'a',
  'è': 'e',
  'é': 'e',
  'ê': 'e',
  'ë': 'e',
  'ì': 'i',
  'í': 'i',
  'î': 'i',
  'ï': 'i',
  'ò': 'o',
  'ó': 'o',
  'ô': 'o',
  'õ': 'o',
  'ö': 'o',
  'ù': 'u',
  'ú': 'u',
  'û': 'u',
  'ü': 'u',
  'ñ': 'n',
  'ç': 'c',
  'ß': 'ss',
};

/// English taken whole into a romanized sentence ([looksLikeItsGloss]).
bool _isLoan(String subject, String english) {
  if (english.length < 4) return false;
  // Inside a longer English word: *cycle* is "bicycle".
  if (subject.length >= 5 && english.contains(subject)) return true;
  // The English word whole, then a short case ending: *hotelge*,
  // *collegelo*, *officil*. A word of five letters or more may be one
  // letter off (*thiruvananthapurathekku*); a shorter one has to be exact,
  // or Kannada *maadidde* would be "made" with an ending.
  if (subject.length > english.length &&
      subject.length - english.length <= 5 &&
      levenshtein(subject.substring(0, english.length), english) <=
          (english.length >= 5 ? 1 : 0)) {
    return true;
  }
  // The same consonants with the vowels moved, an h dropped or added:
  // *aappil* "apple", *disembar* "December", *dilli* "Delhi".
  final skeleton = _consonants(subject).replaceAll('h', '');
  return math.min(subject.length, english.length) >= 4 &&
      skeleton.length >= 2 &&
      skeleton == _consonants(english).replaceAll('h', '') &&
      levenshtein(subject, english) <= (skeleton.length >= 4 ? 3 : 2);
}

String _consonants(String key) => key.replaceAll(RegExp('[aeiouy]'), '');

/// English spelled the way a romanization would write the sound, so *tikat*
/// is seen to be "ticket" and *fon* "phone".
String _saidAs(String english) => english
    .toLowerCase()
    .replaceAll('ck', 'k')
    .replaceAll('ph', 'f')
    .replaceAll('qu', 'kw')
    .replaceAll(RegExp('c(?=[eiy])'), 's')
    .replaceAll('c', 'k');
