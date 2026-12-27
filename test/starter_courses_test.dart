import 'package:flutter_test/flutter_test.dart';
import 'package:words625/application/lesson/course_exercise_factory.dart';
import 'package:words625/core/enums.dart';
import 'package:words625/courses/courses.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const starters = [
    TargetLanguage.navajo,
    TargetLanguage.quechua,
    TargetLanguage.zulu,
  ];
  for (final language in starters) {
    test('${language.name} has playable, localised starter courses', () async {
      final groups = await courseRepository.courses(
        language,
        firstName: 'Rishi',
      );
      final courses = groups.expand((row) => row).toList();
      expect(courses.map((c) => c.courseId), [
        'words',
        'basics',
        'greetings',
        'food',
      ]);
      final words = courses.first.levels!.expand((l) => l.words!);
      expect(words.length, 85);
      expect(words.any((w) => w.word.startsWith('review_')), isFalse);
      final dictionary = courseRepository.cachedDictionary(language)!;
      for (final course in courses.skip(1)) {
        expect(course.levels, hasLength(5));
        for (final level in course.levels!) {
          expect(level.questions, hasLength(8));
          final stages = const CourseExerciseFactory().buildStages(
            context: CourseExerciseContext(
              language: language,
              courseId: course.courseId!,
              levelNumber: level.level!,
              dictionary: dictionary,
            ),
            questions: level.questions!,
          );
          expect(stages.map((s) => s.exercises.length), [6, 8, 6]);
          for (final stage in stages) {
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
