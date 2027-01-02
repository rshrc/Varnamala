import '../../scene/rive/story_rive_cast.dart';

import 'package:flutter/material.dart';
import 'package:words625/views/story/reader/story_reader_controller.dart';
import 'package:words625/views/story/scene/engine/story_palette.dart';
import 'package:words625/views/theme.dart';

/// The picture. Tapping it moves the story on; before the first line it
/// carries the Start button.
class StorySceneView extends StatelessWidget {
  const StorySceneView({super.key, required this.controller});

  final StoryReaderController controller;

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);
    return Container(
      // The frame. The picture inside keeps its own shape.
      decoration: ShapeDecoration(
        color: context.appSurface,
        shape: context.appCardShape(depth: 4),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.large - 1.5),
        child: AspectRatio(
          aspectRatio: storyWorldWidth / storyWorldHeight,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapUp: (details) {
              if (controller.started &&
                  controller.game.tapScene(details.localPosition)) {
                return;
              }
              controller.next();
            },
            child: Stack(
              fit: StackFit.expand,
              children: [
                AnimatedSwitcher(
                  duration: still
                      ? Duration.zero
                      : const Duration(milliseconds: 380),
                  child: RivePanel(
                    controller.game,
                    key: ObjectKey(controller.game),
                  ),
                ),
                if (!controller.started)
                  ColoredBox(
                    color: StoryInk.ink.withValues(alpha: 0.35),
                    child: Center(
                      child: FilledButton(
                        onPressed: controller.next,
                        style: const ButtonStyle(
                          minimumSize: WidgetStatePropertyAll(Size(76, 68)),
                          padding: WidgetStatePropertyAll(
                            EdgeInsets.only(bottom: 4),
                          ),
                        ),
                        child: const Icon(
                          Icons.play_arrow_rounded,
                          size: 42,
                          semanticLabel: 'Start',
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
