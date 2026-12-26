import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:words625/views/lesson/exercises/widgets/tappable_gloss_text.dart';

void main() {
  testWidgets('tapping a target word shows its dictionary meaning', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TappableGlossText(
            text: 'Amar bari.',
            style: const TextStyle(fontSize: 24),
            meaningLookup: (word) => switch (word) {
              'Amar' => 'my',
              'bari.' => 'house',
              _ => null,
            },
          ),
        ),
      ),
    );

    await tester.tap(find.text('Amar'));
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('my'), findsOneWidget);
  });
  // On a desktop the pointer is a mouse. Flutter shows a tooltip on hover and
  // treats a click as dismiss, so clicking the word used to hide its meaning.
  testWidgets('clicking a word with a mouse keeps its meaning open', (
    tester,
  ) async {
    var opened = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TappableGlossText(
            text: 'Amar bari.',
            style: const TextStyle(fontSize: 24),
            meaningLookup: (word) => word == 'Amar' ? 'my' : null,
            onMeaningOpened: () => opened++,
          ),
        ),
      ),
    );

    final word = tester.getCenter(find.text('Amar'));
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);
    await mouse.moveTo(word);
    await tester.pump(const Duration(milliseconds: 300));
    await mouse.down(word);
    await tester.pump(const Duration(milliseconds: 90));
    await mouse.up();
    await tester.pumpAndSettle();

    expect(find.text('my'), findsOneWidget);
    expect(opened, 1);
  });
}
