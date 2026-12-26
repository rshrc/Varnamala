import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:words625/views/app_motion.dart';
import 'package:words625/views/lesson/exercises/widgets/exercise_choice_tile.dart';
import 'package:words625/views/theme.dart';

void main() {
  Widget screen({
    bool still = false,
    bool selected = false,
    int question = 1,
  }) => MaterialApp(
    theme: buildAppTheme(paletteById('orbit'), Brightness.dark),
    home: MediaQuery(
      data: MediaQueryData(disableAnimations: still),
      child: Scaffold(
        body: Builder(
          builder: (context) => Column(
            children: [
              const Text('Prompt').arrive(context, key: ValueKey(question)),
              ExerciseChoiceTile(
                text: 'neeru',
                selected: selected,
                number: 1,
                onTap: () {},
              ),
            ],
          ),
        ),
      ),
    ),
  );

  testWidgets(
    'a new question moves once and selection keeps the prompt in place',
    (tester) async {
      double top() => tester.getTopLeft(find.text('Prompt')).dy;
      await tester.pumpWidget(screen());
      final start = top();
      await tester.pumpAndSettle();
      final settled = top();
      final labelPosition = tester.getTopLeft(find.text('neeru'));
      expect(start - settled, closeTo(7, .01));
      await tester.pumpWidget(screen(selected: true));
      expect(
        find.ancestor(
          of: find.byIcon(Icons.check_circle_rounded),
          matching: find.byType(Animate),
        ),
        findsOneWidget,
      );
      expect(top(), settled);
      expect(tester.getTopLeft(find.text('neeru')), labelPosition);
      await tester.pumpAndSettle();
      await tester.pumpWidget(screen(question: 2));
      expect(top(), start);
      await tester.pumpAndSettle();
      expect(top(), settled);
    },
  );

  testWidgets(
    'reduced motion keeps the selection visible without transitions',
    (tester) async {
      await tester.pumpWidget(screen(still: true, selected: true));
      expect(find.byIcon(Icons.check_circle_rounded), findsOneWidget);
      expect(find.byType(Animate), findsNothing);
      expect(tester.getTopLeft(find.text('Prompt')).dy, 0);
    },
  );
}
