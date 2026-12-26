import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:words625/courses/story.dart';
import 'package:words625/views/story/scene/rive/story_rive_cast.dart';

void main() {
  testWidgets('Rive fills the loose constraints inside the reader crossfade', (
    tester,
  ) async {
    final cast = await tester.runAsync(() async {
      final story = await StoryRepository().load(
        series: 'dev-in-the-city',
        episode: 's1e04',
        lang: 'kn',
      );
      final panel = StoryRiveCast(
        scene: story.scene,
        panel: story.scene.panels.first,
      );
      await panel.ready;
      return panel;
    });
    expect(cast, isNotNull);
    await tester.pumpWidget(
      Center(
        child: SizedBox(
          width: 400,
          height: 260,
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 380),
            child: RivePanel(cast!),
          ),
        ),
      ),
    );
    // The asset future was created in the real async zone above.
    await tester.runAsync(() async {
      await cast.ready;
    });
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 33));
    expect(
      tester.getSize(
        find.descendant(
          of: find.byType(RivePanel),
          matching: find.byType(CustomPaint),
        ),
      ),
      const Size(400, 260),
    );
    expect(cast.tapScene(const Offset(200, 40)), isTrue);
    cast.reducedMotion = true;
    expect(cast.tapScene(const Offset(200, 40)), isFalse);
    cast.close();
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
