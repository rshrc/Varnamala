import 'dart:ui';

import 'package:flame/components.dart';
import 'package:words625/views/story/scene/engine/story_palette.dart';
import 'package:words625/views/story/scene/engine/paint_kit.dart';

/// Similar bags, each with its owner's tag tied to the handle.
class KochiBag extends PositionComponent {
  KochiBag({required double x, required double ground, required this.blue})
    : super(position: Vector2(x, ground), priority: 2);

  final bool blue;

  @override
  void render(Canvas canvas) {
    final edge = fillOf(blue ? StoryInk.denim : StoryInk.brickShade);
    final shell = fillOf(blue ? StoryInk.teal : StoryInk.brick);
    canvas.drawOval(
      const Rect.fromLTRB(-19, -5, 19, 2),
      fillOf(StoryInk.ink.withValues(alpha: 0.15)),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTRB(-7, -31, 7, -18),
        const Radius.circular(4),
      ),
      edge,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTRB(-17, -24, 17, 0),
        const Radius.circular(5),
      ),
      shell,
    );
    canvas.drawRect(const Rect.fromLTRB(-17, -10, 17, -7), edge);
    canvas.drawRect(
      const Rect.fromLTRB(4, -25, 10, -17),
      fillOf(StoryInk.paper),
    );
    canvas.drawLine(
      const Offset(6, -21),
      const Offset(9, -21),
      fillOf(StoryInk.shutter)..strokeWidth = 1,
    );
  }
}
