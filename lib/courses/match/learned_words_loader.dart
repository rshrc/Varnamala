// Flutter imports:
import 'package:flutter/services.dart';

// Project imports:
import 'package:words625/application/lesson/interactive_course_progress.dart';
import 'package:words625/core/enums.dart';
import 'package:words625/courses/concept_catalogue.dart';
import 'package:words625/courses/courses.dart';
import 'package:words625/courses/match/learned_words.dart';
import 'package:words625/domain/match/learned_word.dart';
import 'package:words625/service/word_scripts.dart';

/// Reads [language]'s path and the learner's progress along it, and returns
/// the words Match Madness may ask about ([LearnedWords]).
Future<List<LearnedWord>> loadLearnedWords(
  TargetLanguage language, {
  AssetBundle? bundle,
}) async {
  // No name: it is spliced into greetings, and is not a word to match.
  final groups = await courseRepository.courses(language, firstName: '');
  final courses = [for (final group in groups) ...group];
  const progress = InteractiveCourseProgress();
  final (dictionary, concepts, scripts) = await (
    courseRepository.dictionary(language),
    conceptCatalogue.load(),
    loadWordScripts(bundle ?? rootBundle, language) ?? Future.value(const {}),
  ).wait;
  return LearnedWords.fromPath(
    courses: courses,
    progress: [for (final course in courses) progress.read(course)],
    dictionary: dictionary,
    concepts: concepts,
    scripts: scripts,
    romanized: !language.hasStandardSpelling,
  );
}
