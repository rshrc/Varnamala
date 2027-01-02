// Package imports:
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:words625/application/lesson/vocabulary_exercise_factory.dart';
import 'package:words625/domain/exercise/interactive_exercise.dart';
import 'package:words625/core/answer_similarity.dart';
import 'package:words625/core/enums.dart';
import 'package:words625/courses/concept_catalogue.dart';
import 'package:words625/courses/course_repository.dart';
import 'package:words625/domain/course/course.dart';

/// Content checks the Ruby validator cannot make, because they depend on the
/// Dart matcher a learner's typing is judged by.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Map<String, Concept> concepts;
  late Map<TargetLanguage, Course> wordCourses;

  setUpAll(() async {
    concepts = await ConceptCatalogue().load();
    wordCourses = {};
    for (final language in TargetLanguage.values.where((l) => l.isOpen)) {
      final groups = await CourseRepository().courses(
        language,
        firstName: 'Rishi',
      );
      final course = groups
          .expand((group) => group)
          .where((course) => course.levels!.first.isVocabulary)
          .firstOrNull;
      if (course != null) wordCourses[language] = course;
    }
  });

  test('every language has a word course', () {
    expect(
      wordCourses.keys.toSet(),
      TargetLanguage.values.where((l) => l.isOpen).toSet(),
      reason: 'First words is missing for some languages',
    );
  });

  test('typing a different word from the same level is always wrong', () {
    for (final entry in wordCourses.entries) {
      for (final level in entry.value.levels!) {
        final words = level.words!;
        for (final word in words) {
          final generated = const VocabularyExerciseFactory().generate(
            context: CourseExerciseContext(
              language: entry.key,
              courseId: 'words',
              levelNumber: level.level!,
              dictionary: const {},
            ),
            word: word,
            pool: words,
            concepts: concepts,
            kind: VocabularyExerciseKind.typeWord,
            position: 0,
          );
          for (final other in words.where((w) => w.concept != word.concept)) {
            expect(
              generated.exercise.isCorrect(TextExerciseResponse(other.word)),
              isFalse,
              reason: '${entry.key}: ${other.word} accepted for ${word.word}',
            );
          }
        }
      }
    }
  });

  test('every word course teaches all concepts exactly once', () {
    for (final entry in wordCourses.entries) {
      final taught = <String>[];
      for (final level in entry.value.levels!) {
        taught.addAll(level.words!.map((word) => word.concept));
      }
      // Cherokee is a partial draft: fewer words, each taught once.
      if (entry.key == TargetLanguage.cherokee) {
        expect(taught.toSet(), hasLength(taught.length));
        expect(concepts.keys.toSet().containsAll(taught), isTrue);
        continue;
      }
      expect(taught, hasLength(85), reason: '${entry.key.name} word count');
      expect(
        taught.toSet(),
        concepts.keys.toSet(),
        reason: '${entry.key.name} does not cover the concept list exactly',
      );
    }
  });

  test('every language teaches a different word for a given concept', () {
    // Not a hard rule - Hindi and Urdu genuinely share most of this
    // vocabulary - but a concept whose word is identical in *every* language
    // is a sign the placeholder was never replaced.
    final byConcept = <String, Set<String>>{};
    for (final course in wordCourses.values) {
      for (final level in course.levels!) {
        for (final word in level.words!) {
          byConcept
              .putIfAbsent(word.concept, () => <String>{})
              .add(romanizationKey(word.word));
        }
      }
    }

    final identical = byConcept.entries
        .where((entry) => entry.value.length == 1)
        .map((entry) => '${entry.key} = ${entry.value.single}')
        .toList();

    expect(
      identical,
      isEmpty,
      reason: 'the same word in all 13 languages:\n${identical.join("\n")}',
    );
  });

  test('no word is left as its own English label', () {
    // A word that is just the English concept back again teaches nothing -
    // the same rule glossTeachesNothing enforces for sentence courses.
    final untranslated = <String>[];
    for (final entry in wordCourses.entries) {
      for (final level in entry.value.levels!) {
        for (final word in level.words!) {
          final label = concepts[word.concept]!.label;
          if (romanizationKey(word.word) == romanizationKey(label) &&
              !(_cognates[entry.key]?.contains(word.concept) ?? false)) {
            untranslated.add(
              '${entry.key.name}: ${word.concept} = ${word.word}',
            );
          }
        }
      }
    }

    expect(untranslated, isEmpty, reason: untranslated.join('\n'));
  });
}

/// Words that really are spelled as in English, so matching the label is
/// the right answer rather than a placeholder left in. Only languages with a
/// standard spelling can have these; a romanized word never legitimately
/// equals its English label.
const _cognates = {
  TargetLanguage.spanish: {'mango', 'no'},
  TargetLanguage.italian: {'banana', 'mango', 'no'},
  // Chat folds to "cat" the way aspirates fold in romanized languages.
  TargetLanguage.french: {'cat', 'fruit'},
  TargetLanguage.german: {'mango', 'baby', 'hand', 'arm', 'finger', 'butter'},
};
