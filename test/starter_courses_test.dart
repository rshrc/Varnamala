import 'package:flutter_test/flutter_test.dart';
import 'package:words625/application/lesson/course_exercise_factory.dart';
import 'package:words625/core/enums.dart';
import 'package:words625/courses/courses.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  // Languages written in their own spelling beyond the original sixteen.
  // Cherokee is still its four starter courses; the rest have all sixteen.
  const drafts = [
    TargetLanguage.french,
    TargetLanguage.navajo,
    TargetLanguage.cherokee,
    TargetLanguage.quechua,
    TargetLanguage.zulu,
  ];
  const starterIds = ['words', 'basics', 'greetings', 'food'];
  for (final language in drafts) {
    test('${language.name} has playable, localised courses', () async {
      final groups = await courseRepository.courses(
        language,
        firstName: 'Rishi',
      );
      final courses = groups.expand((row) => row).toList();
      final ids = courses.map((c) => c.courseId).toList();
      // Cherokee is a partial draft: only what it can stand behind.
      final partial = language == TargetLanguage.cherokee;
      if (partial) {
        expect(ids, starterIds);
      } else {
        expect(ids, hasLength(16));
        expect(ids.toSet(), hasLength(16));
        expect(ids, containsAll(starterIds));
      }
      final words = courses.first.levels!.expand((l) => l.words!);
      expect(words.length, partial ? greaterThanOrEqualTo(40) : 85);
      expect(words.any((w) => w.word.startsWith('review_')), isFalse);
      final dictionary = courseRepository.cachedDictionary(language)!;
      for (final course in courses.skip(1)) {
        expect(
          course.levels!.length,
          partial ? inInclusiveRange(2, 5) : inInclusiveRange(5, 6),
          reason: '${course.courseId}',
        );
        for (final level in course.levels!) {
          expect(level.questions!.length, inInclusiveRange(8, 10));
          final stages = const CourseExerciseFactory().buildStages(
            context: CourseExerciseContext(
              language: language,
              courseId: course.courseId!,
              levelNumber: level.level!,
              dictionary: dictionary,
            ),
            questions: level.questions!,
          );
          expect(stages, hasLength(3));
          for (final stage in stages) {
            expect(stage.exercises, isNotEmpty);
            expect(
              stage.exercises.map((e) => e.sourceQuestionId).toSet(),
              hasLength(stage.exercises.length),
            );
          }
        }
      }
    });
  }
}
