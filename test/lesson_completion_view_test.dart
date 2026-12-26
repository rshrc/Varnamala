import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:words625/application/lesson/course_exercise_factory.dart';
import 'package:words625/application/lesson/interactive_course_progress.dart';
import 'package:words625/domain/course/course.dart';
import 'package:words625/views/lesson/components/interactive_completion_view.dart';
import 'package:words625/views/theme.dart';
import 'package:words625/views/widgets/maya.dart';

void main() {
  for (final (stage, action) in [
    (LessonStageKind.discover, 'xp_spin'),
    (LessonStageKind.build, 'spin'),
    (LessonStageKind.recall, 'fly'),
    (LessonStageKind.recall, 'league_up'),
    (LessonStageKind.discover, 'correct'),
  ]) {
    testWidgets('completion shows Maya $action and only earned XP', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final replay = action == 'correct';
      await tester.pumpWidget(
        MaterialApp(
          theme: action == 'league_up'
              ? buildAppTheme(paletteById('orbit'), Brightness.dark)
              : VarnamalaTheme.lightTheme,
          home: InteractiveCompletionView(
            course: const Course(courseName: 'First Words'),
            stage: stage,
            isReplay: replay,
            completion: InteractiveProgressAdvance(
              committed: !replay,
              unitCompleted: action == 'league_up',
              courseCompleted: action == 'league_up',
              unitWasPerfect: true,
            ),
            xpEarned: 15,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.widget<Maya>(find.byType(Maya)).action, action);
      expect(find.text('+15 XP'), replay ? findsNothing : findsOneWidget);
      expect(find.text('Continue on path').hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
