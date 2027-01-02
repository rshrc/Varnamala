import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:streaming_shared_preferences/streaming_shared_preferences.dart';

import 'package:words625/application/lesson/interactive_course_progress.dart';
import 'package:words625/application/lesson/vocabulary_exercise_factory.dart';
import 'package:words625/core/answer_similarity.dart';
import 'package:words625/core/enums.dart';
import 'package:words625/courses/concept_catalogue.dart';
import 'package:words625/courses/picture_practice.dart';
import 'package:words625/di/injection.dart';
import 'package:words625/domain/course/course.dart';
import 'package:words625/domain/exercise/interactive_exercise.dart';
import 'package:words625/service/locator.dart';
import 'package:words625/views/courses/components/picture_practice_menu.dart';
import 'package:words625/views/theme.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'every optional word plays with four distinct choices and valid art',
    () async {
      final pictures = <String>{};
      for (final language in TargetLanguage.values.where(
        PicturePractice.offeredIn,
      )) {
        for (final module in PicturePractice.values) {
          final course = await module.load(language);
          expect(course.language, language.name);
          expect(
            course.levels!.map((level) => level.words!.length),
            module == PicturePractice.colours ? [11] : [11, 10, 8, 6, 4],
          );
          for (final level in course.levels!) {
            final words = level.words!;
            final concepts = PicturePractice.conceptsFor(course, level)!;
            final seen = <String>{};
            expect(
              words.map((w) => spellingKey(w.word)).toSet(),
              hasLength(words.length),
              reason: '$language ${level.level} ${words.map((w) => w.word)}',
            );
            for (final stage in LessonStageKind.values) {
              final generated = const VocabularyExerciseFactory().buildStage(
                context: CourseExerciseContext(
                  language: language,
                  courseId: course.courseId!,
                  levelNumber: level.level!,
                  dictionary: const {},
                ),
                words: words,
                concepts: concepts,
                stage: stage,
              );
              for (final item in generated.exercises) {
                seen.add(item.sourceSentence);
                if (item.exercise case final PictureChoiceExercise choice) {
                  expect(
                    choice.options.map((o) => o.text).toSet(),
                    hasLength(4),
                  );
                  expect(
                    choice.isCorrect(
                      ChoiceExerciseResponse(choice.correctOptionId),
                    ),
                    isTrue,
                  );
                } else {
                  final typed = item.exercise as FillBlankTextExercise;
                  for (final other in words.where(
                    (w) => w.word != item.sourceSentence,
                  )) {
                    expect(
                      typed.isCorrect(TextExerciseResponse(other.word)),
                      isFalse,
                      reason:
                          '$language: ${other.word} accepted for ${item.sourceSentence}',
                    );
                  }
                  expect(
                    typed.isCorrect(TextExerciseResponse(item.sourceSentence)),
                    isTrue,
                  );
                }
              }
            }
            expect(seen, words.map((w) => w.word).toSet());
            pictures.addAll(concepts.values.map((c) => c.art));
          }
        }
      }
      expect(pictures, hasLength(48));
      pictures.addAll(
        (await ConceptCatalogue().load()).values.map((c) => c.art),
      );
      for (final path in pictures) {
        final data = await vg.loadPicture(SvgAssetLoader(path), null);
        expect(data.size.isEmpty, isFalse, reason: path);
        data.picture.dispose();
      }
    },
  );

  testWidgets(
    'optional progress is separate from the path and switches with language',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      debugResetStreamingSharedPreferencesInstance();
      final prefs = await StreamingSharedPreferences.instance;
      getIt.registerSingleton<AppPrefs>(AppPrefs(prefs));
      addTearDown(() => getIt.unregister<AppPrefs>());
      const progress = InteractiveCourseProgress();
      final course = await PicturePractice.numbers.load(TargetLanguage.hindi);
      expect(course.levels!.first.words![3].gloss, '3 · ३');
      await progress.advance(
        course: course,
        expectedUnitIndex: 0,
        expectedStage: LessonStageKind.discover,
        stageWasPerfect: true,
      );
      final path = Course(
        courseId: 'numbers',
        courseName: 'Numbers',
        language: 'hindi',
        levels: course.levels,
      );
      expect(progress.read(path).completedPlayableLessons, 0);
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      for (final language in [TargetLanguage.hindi, TargetLanguage.tamil]) {
        await tester.pumpWidget(
          MaterialApp(
            theme: VarnamalaTheme.lightTheme,
            home: Scaffold(body: PicturePracticeMenu(language: language)),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Colours  0/3'), findsOneWidget);
        expect(
          find.text(
            language == TargetLanguage.hindi
                ? 'Numbers  1/15'
                : 'Numbers  0/15',
          ),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
      }
    },
  );
}
