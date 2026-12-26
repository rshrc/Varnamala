import 'dart:ui';

import 'package:flame/components.dart';
import 'package:words625/views/story/scene/engine/story_palette.dart';
import 'package:words625/views/story/scene/engine/paint_kit.dart';

/// Anu's print shop, with spare ink, pinned proofs and a worktable.
class KochiPrintshopBackdrop extends PositionComponent {
  KochiPrintshopBackdrop() : super(priority: -10);

  static const ground = 224.0;

  late final Picture _picture = () {
    final recorder = PictureRecorder();
    _paint(Canvas(recorder));
    return recorder.endRecording();
  }();

  @override
  void render(Canvas canvas) => canvas.drawPicture(_picture);

  static void _paint(Canvas canvas) {
    canvas.drawRect(
      const Rect.fromLTWH(0, 0, storyWorldWidth, ground),
      fillOf(StoryInk.paper),
    );
    canvas.drawRect(
      const Rect.fromLTRB(0, 160, storyWorldWidth, ground),
      fillOf(StoryInk.skyline),
    );
    canvas.drawRect(
      const Rect.fromLTRB(0, ground, storyWorldWidth, storyWorldHeight),
      fillOf(StoryInk.khaki),
    );
    canvas.drawRect(
      const Rect.fromLTRB(155, 167, 251, 223),
      fillOf(StoryInk.brickShade),
    );
    canvas.drawRect(
      const Rect.fromLTRB(150, 160, 256, 174),
      fillOf(StoryInk.shutter),
    );
    canvas.drawRect(
      const Rect.fromLTRB(177, 138, 229, 160),
      fillOf(StoryInk.denim),
    );
    canvas.drawRect(
      const Rect.fromLTRB(184, 146, 221, 154),
      fillOf(StoryInk.paper),
    );
    final swatches = [
      StoryInk.teal,
      StoryInk.marigold,
      StoryInk.brick,
      StoryInk.leaf,
    ];
    for (var i = 0; i < swatches.length; i++) {
      final x = 22.0 + 16 * i;
      canvas.drawRect(
        Rect.fromLTWH(x, 105.0 - 2 * i, 11, 25.0 + 2 * i),
        fillOf(swatches[i]),
      );
    }
    canvas.drawRect(
      const Rect.fromLTRB(17, 130, 89, 136),
      fillOf(StoryInk.leafShade),
    );
    canvas.drawRect(
      const Rect.fromLTRB(151, 37, 343, 111),
      fillOf(StoryInk.khakiShade),
    );
    for (var i = 0; i < 4; i++) {
      final x = 161.0 + i * 44;
      final y = 45.0 + (i % 2) * 8;
      canvas.drawRect(Rect.fromLTWH(x, y, 35, 46), fillOf(StoryInk.paper));
      canvas.drawRect(
        Rect.fromLTWH(x + 4, y + 7, 27, 21),
        fillOf(swatches[i].withValues(alpha: 0.73)),
      );
      canvas.drawLine(
        Offset(x + 5, y + 36),
        Offset(x + 20, y + 36),
        fillOf(StoryInk.shutter)..strokeWidth = 1.6,
      );
      canvas.drawCircle(Offset(x + 17, y + 3), 2, fillOf(StoryInk.brick));
    }
  }
}
