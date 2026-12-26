import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flutter/animation.dart';
import 'package:words625/views/story/scene/engine/story_palette.dart';
import 'package:words625/views/story/scene/engine/paint_kit.dart';

/// Chalk on the road: a crease at each end, so it is a pitch and not a lane.
class ChalkPitch extends PositionComponent {
  ChalkPitch() : super(priority: -4);

  @override
  void render(Canvas canvas) {
    final chalk = Paint()
      ..color = const Color(0xFFFFFFFF).withValues(alpha: 0.8)
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(236, 210), const Offset(292, 210), chalk);
    canvas.drawLine(const Offset(240, 210), const Offset(232, 226), chalk);
    canvas.drawLine(const Offset(80, 210), const Offset(132, 210), chalk);
    canvas.drawLine(
      const Offset(250, 226),
      const Offset(246, 236),
      chalk..color = chalk.color.withValues(alpha: 0.4),
    );
  }
}

/// `bg.cricket_lane`: the lane behind the houses where Sunday cricket
/// happens. Bright house fronts, a balcony with plants, a bicycle against a
/// wall, cables overhead, a mango tree hanging over the end.
class CricketLaneBackdrop extends PositionComponent {
  CricketLaneBackdrop() : super(priority: -10);

  late final Picture _picture = recordPicture(_paint);

  @override
  void render(Canvas canvas) => canvas.drawPicture(_picture);

  static void _paint(Canvas canvas) {
    canvas.drawRect(
      const Rect.fromLTWH(0, 0, storyWorldWidth, storyWorldHeight),
      Paint()..color = StoryInk.paper,
    );
    final houses = [
      (0.0, 92.0, 70.0, Color.lerp(StoryInk.paper, StoryInk.teal, 0.4)!),
      (92.0, 108.0, 54.0, Color.lerp(StoryInk.paper, StoryInk.marigold, 0.55)!),
      (200.0, 116.0, 76.0, Color.lerp(StoryInk.paper, StoryInk.brick, 0.35)!),
      (316.0, 84.0, 60.0, Color.lerp(StoryInk.paper, StoryInk.leaf, 0.4)!),
    ];
    for (final (x, w, top, color) in houses) {
      canvas.drawRect(
        Rect.fromLTRB(x, top, x + w, 198),
        Paint()..color = color,
      );
      canvas.drawRect(
        Rect.fromLTRB(x - 2, top - 4, x + w + 2, top + 2),
        Paint()..color = const Color(0xFFFFFFFF).withValues(alpha: 0.8),
      );
      // A window with a grille on each, and a door.
      canvas.drawRect(
        Rect.fromLTWH(x + 12, top + 20, 24, 22),
        Paint()..color = StoryInk.interior,
      );
      for (var gx = x + 16; gx < x + 36; gx += 5) {
        canvas.drawLine(
          Offset(gx, top + 20),
          Offset(gx, top + 42),
          Paint()
            ..color = StoryInk.ink
            ..strokeWidth = 0.9,
        );
      }
      canvas.drawRect(
        Rect.fromLTWH(x + w - 34, 150, 22, 48),
        Paint()..color = StoryInk.brickShade,
      );
    }
    // Balcony with potted plants.
    canvas.drawRect(
      const Rect.fromLTRB(150, 100, 196, 104),
      Paint()..color = const Color(0xFFFFFFFF),
    );
    for (final x in [154.0, 168.0, 182.0]) {
      canvas.drawRect(
        Rect.fromLTWH(x, 92, 8, 8),
        Paint()..color = StoryInk.brick,
      );
      canvas.drawCircle(Offset(x + 4, 89), 5, Paint()..color = StoryInk.leaf);
    }
    // Water tank on a roof, cables across.
    canvas.drawRRect(
      RRect.fromLTRBR(222, 52, 244, 76, const Radius.circular(3)),
      Paint()..color = StoryInk.ink.withValues(alpha: 0.7),
    );
    final cable = Paint()
      ..color = StoryInk.ink.withValues(alpha: 0.3)
      ..strokeWidth = 0.9
      ..style = PaintingStyle.stroke;
    canvas.drawPath(
      Path()
        ..moveTo(0, 40)
        ..quadraticBezierTo(200, 70, 400, 34),
      cable,
    );
    // A mango tree leaning over the far end.
    final leaf = Paint()..color = StoryInk.leaf;
    for (final (x, y, r) in [
      (372.0, 30.0, 30.0),
      (400.0, 52.0, 26.0),
      (346.0, 14.0, 20.0),
    ]) {
      canvas.drawCircle(Offset(x, y), r, leaf);
    }
    for (final (x, y) in [(360.0, 40.0), (384.0, 58.0), (392.0, 30.0)]) {
      canvas.drawOval(
        Rect.fromCenter(center: Offset(x, y), width: 6, height: 8),
        Paint()..color = StoryInk.marigold,
      );
    }
    // A bicycle against the last wall.
    final frame = Paint()
      ..color = StoryInk.teal
      ..strokeWidth = 1.8
      ..style = PaintingStyle.stroke;
    canvas.drawCircle(const Offset(334, 190), 8, frame..color = StoryInk.ink);
    canvas.drawCircle(const Offset(364, 190), 8, frame);
    canvas.drawPath(
      Path()
        ..moveTo(334, 190)
        ..lineTo(346, 176)
        ..lineTo(364, 190)
        ..moveTo(346, 176)
        ..lineTo(360, 176),
      Paint()
        ..color = StoryInk.teal
        ..strokeWidth = 1.8
        ..style = PaintingStyle.stroke,
    );
    // The lane: packed earth, a chalked crease.
    canvas.drawRect(
      const Rect.fromLTRB(0, 198, storyWorldWidth, storyWorldHeight),
      Paint()..color = Color.lerp(StoryInk.paper, StoryInk.khakiShade, 0.45)!,
    );
    canvas.drawLine(
      const Offset(226, 222),
      const Offset(298, 222),
      Paint()
        ..color = const Color(0xFFFFFFFF).withValues(alpha: 0.8)
        ..strokeWidth = 1.4,
    );
  }
}
