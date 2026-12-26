import 'dart:ui';

import 'package:flame/components.dart';
import 'package:words625/views/story/scene/engine/story_palette.dart';
import 'package:words625/views/story/scene/engine/paint_kit.dart';

/// A photograph, letter, route map or public notice in the Kochi stories.
class KochiPaper extends PositionComponent {
  KochiPaper(this.kind, {required double x, required double y})
    : super(position: Vector2(x, y), priority: 2);

  final String kind;

  @override
  void render(Canvas canvas) {
    if (kind != 'kochi_letter' && kind != 'kochi_door_photo') {
      canvas.drawRect(
        const Rect.fromLTRB(-2, -14, 2, 39),
        fillOf(StoryInk.denim),
      );
    }
    if (kind == 'kochi_letter') {
      canvas.drawRect(
        const Rect.fromLTRB(-20, -12, 20, 11),
        fillOf(StoryInk.marigold),
      );
      final fold = Path()
        ..moveTo(-19, -11)
        ..lineTo(0, 2)
        ..lineTo(19, -11);
      canvas.drawPath(
        fold,
        fillOf(StoryInk.brickShade)..style = PaintingStyle.stroke,
      );
      return;
    }
    canvas.drawRect(
      const Rect.fromLTRB(-25, -19, 25, 19),
      fillOf(StoryInk.paper),
    );
    canvas.drawRect(
      const Rect.fromLTRB(-25, -19, 25, 19),
      fillOf(StoryInk.shutter)..style = PaintingStyle.stroke,
    );
    if (kind == 'kochi_door_photo') {
      canvas.drawRect(
        const Rect.fromLTRB(-21, -15, 21, 13),
        fillOf(StoryInk.khaki),
      );
      canvas.drawRect(
        const Rect.fromLTRB(-2, -5, 18, 12),
        fillOf(StoryInk.teal),
      );
      canvas.drawOval(
        const Rect.fromLTRB(-19, -10, -8, 8),
        fillOf(StoryInk.leaf),
      );
    } else if (kind == 'kochi_route_map' || kind == 'kochi_wet_route_map') {
      final route = Path()
        ..moveTo(-17, 10)
        ..lineTo(-5, 10)
        ..lineTo(-5, -6)
        ..lineTo(16, -6);
      canvas.drawPath(
        route,
        fillOf(kind == 'kochi_wet_route_map' ? StoryInk.shutter : StoryInk.teal)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3,
      );
      canvas.drawCircle(
        const Offset(16, -6),
        4,
        fillOf(
          kind == 'kochi_wet_route_map' ? StoryInk.footpath : StoryInk.brick,
        ),
      );
    } else {
      for (final y in [-10.0, -3.0, 4.0, 11.0]) {
        canvas.drawLine(
          Offset(-17, y),
          Offset(17 - y.abs() / 2, y),
          fillOf(StoryInk.denim),
        );
      }
    }
  }
}
