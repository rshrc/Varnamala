import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:words625/views/story/scene/engine/idle_bit.dart';
import 'package:words625/views/story/scene/engine/paint_kit.dart';
import 'package:words625/views/story/scene/engine/story_palette.dart';

/// `bg.raja_swing`: Raja, the festival of the earth. A banyan in a
/// courtyard at dusk, the monsoon clouds pink over it, rice-paste jhoti
/// patterns on the ground, and from a low branch a swing wound with
/// marigolds. The swing itself is [RajaSwing], which sways.
class RajaSwingBackdrop extends PositionComponent {
  RajaSwingBackdrop() : super(priority: -10);

  static const double ground = 224;

  late final Picture _picture = recordPicture(_paint);

  @override
  void render(Canvas canvas) => canvas.drawPicture(_picture);

  static final _bark = Color.lerp(StoryInk.brickShade, StoryInk.ink, 0.35)!;

  void _paint(Canvas canvas) {
    canvas.drawRect(
      const Rect.fromLTWH(0, 0, storyWorldWidth, ground),
      Paint()
        ..shader = Gradient.linear(
          Offset.zero,
          const Offset(0, ground),
          [
            Color.lerp(StoryInk.teal, storyNightSky, 0.3)!,
            storyDawnPink,
            storyDawnGold,
          ],
          [0, 0.55, 1],
        ),
    );
    // Monsoon clouds, heavy and lit from below.
    for (final (x, y, r) in [
      (60.0, 50.0, 30.0),
      (100.0, 40.0, 36.0),
      (300.0, 56.0, 30.0),
      (350.0, 46.0, 38.0),
    ]) {
      canvas.drawCircle(
        Offset(x, y),
        r,
        fillOf(Color.lerp(storyDawnPink, StoryInk.ink, 0.15)!),
      );
    }
    // A courtyard wall with houses beyond.
    canvas.drawRect(
      const Rect.fromLTRB(0, 170, storyWorldWidth, ground),
      fillOf(Color.lerp(StoryInk.paper, StoryInk.marigold, 0.25)!),
    );
    canvas.drawRect(
      const Rect.fromLTRB(0, 166, storyWorldWidth, 172),
      fillOf(StoryInk.brickShade),
    );
    // The banyan: a broad trunk, aerial roots, a canopy filling the top.
    canvas.drawRect(const Rect.fromLTRB(30, 70, 74, ground), fillOf(_bark));
    for (final x in [20.0, 84.0, 96.0]) {
      canvas.drawLine(Offset(x, 60), Offset(x + 2, ground), strokeOf(_bark, 2));
    }
    // The branch the swing hangs from.
    canvas.drawPath(
      Path()
        ..moveTo(60, 72)
        ..quadraticBezierTo(180, 44, 300, 58)
        ..lineTo(300, 64)
        ..quadraticBezierTo(180, 52, 60, 82)
        ..close(),
      fillOf(_bark),
    );
    final leaves = fillOf(StoryInk.leafShade);
    for (var i = 0; i < 18; i++) {
      canvas.drawCircle(Offset(i * 20.0 - 4, 30 + (i % 3) * 10.0), 26, leaves);
    }
    for (var i = 0; i < 12; i++) {
      canvas.drawCircle(
        Offset(30 + i * 26.0, 52 + (i % 2) * 6.0),
        12,
        fillOf(StoryInk.leaf),
      );
    }
    // The ground: earth, with white jhoti drawn in rice paste.
    canvas.drawRect(
      const Rect.fromLTRB(0, ground, storyWorldWidth, storyWorldHeight),
      fillOf(Color.lerp(StoryInk.brick, StoryInk.khaki, 0.45)!),
    );
    final jhoti = strokeOf(StoryInk.paper, 1.4);
    for (final cx in [120.0, 200.0, 280.0]) {
      final c = Offset(cx, 242);
      canvas.drawOval(Rect.fromCenter(center: c, width: 40, height: 12), jhoti);
      for (var i = 0; i < 8; i++) {
        final a = i * math.pi / 4;
        canvas.drawCircle(
          c + Offset(math.cos(a) * 26, math.sin(a) * 8),
          2,
          jhoti,
        );
      }
      // Little feet, the goddess walking in.
      canvas.drawOval(
        Rect.fromCenter(center: c.translate(-4, 0), width: 3, height: 5),
        fillOf(StoryInk.paper),
      );
      canvas.drawOval(
        Rect.fromCenter(center: c.translate(4, -1), width: 3, height: 5),
        fillOf(StoryInk.paper),
      );
    }
  }
}

/// The swing, ropes wound with marigolds, swaying from the banyan.
class RajaSwing extends IdleBit {
  RajaSwing()
    : super(seconds: 4, chance: 1, position: Vector2(200, 58), priority: -6);

  @override
  void render(Canvas canvas) {
    final swing = math.sin(t * math.pi * 2) * 0.12;
    canvas.save();
    canvas.rotate(swing);
    for (final x in [-26.0, 26.0]) {
      canvas.drawLine(
        Offset(x, 0),
        Offset(x, 112),
        strokeOf(StoryInk.khakiShade, 1.6),
      );
      for (var y = 6.0; y < 110; y += 7) {
        canvas.drawCircle(
          Offset(x, y),
          2.4,
          fillOf((y ~/ 7).isEven ? StoryInk.marigold : StoryInk.brick),
        );
      }
    }
    canvas.drawRRect(
      RRect.fromLTRBR(-34, 110, 34, 117, const Radius.circular(2)),
      fillOf(Color.lerp(StoryInk.brickShade, StoryInk.ink, 0.2)!),
    );
    canvas.restore();
  }
}
