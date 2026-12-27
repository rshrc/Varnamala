import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:words625/views/story/scene/engine/paint_kit.dart';
import 'package:words625/views/story/scene/engine/story_palette.dart';

/// The morning after a cyclone, laid over a street: a fallen branch, a
/// snapped wire hanging, torn leaves, standing water. Drawn just in front
/// of the backdrop and behind the people.
class StormDebris extends PositionComponent {
  StormDebris({this.ground = 222}) : super(priority: -9);

  final double ground;

  late final Picture _picture = recordPicture(_paint);

  @override
  void render(Canvas canvas) => canvas.drawPicture(_picture);

  void _paint(Canvas canvas) {
    // Puddles across the street, the sky in them.
    for (final (x, w) in [(30.0, 70.0), (190.0, 54.0), (300.0, 80.0)]) {
      canvas.drawOval(
        Rect.fromLTWH(x, ground + 8, w, 9),
        fillOf(
          Color.lerp(
            StoryInk.skyline,
            StoryInk.teal,
            0.25,
          )!.withValues(alpha: 0.85),
        ),
      );
    }
    // A branch torn off and lying across the gate.
    final bark = Color.lerp(StoryInk.brickShade, StoryInk.ink, 0.35)!;
    canvas.drawLine(
      Offset(250, ground + 2),
      Offset(390, ground - 14),
      strokeOf(bark, 6),
    );
    canvas.drawLine(
      Offset(300, ground - 4),
      Offset(318, ground - 30),
      strokeOf(bark, 3),
    );
    canvas.drawLine(
      Offset(350, ground - 9),
      Offset(372, ground - 34),
      strokeOf(bark, 3),
    );
    final random = math.Random(3);
    for (var i = 0; i < 26; i++) {
      final along = random.nextDouble();
      final at =
          Offset(250 + 140 * along, ground + 2 - 16 * along) +
          Offset(random.nextDouble() * 30 - 15, -random.nextDouble() * 26);
      canvas.drawOval(
        Rect.fromCenter(center: at, width: 9, height: 4),
        fillOf(i.isEven ? StoryInk.leaf : StoryInk.leafShade),
      );
    }
    // Leaves strewn everywhere else.
    for (var i = 0; i < 30; i++) {
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(
            random.nextDouble() * storyWorldWidth,
            ground + 4 + random.nextDouble() * 30,
          ),
          width: 6,
          height: 3,
        ),
        fillOf(StoryInk.leafShade.withValues(alpha: 0.8)),
      );
    }
    // A wire down from the pole, looping to the ground.
    canvas.drawPath(
      Path()
        ..moveTo(12, 40)
        ..quadraticBezierTo(40, 150, 90, ground + 6),
      strokeOf(StoryInk.ink.withValues(alpha: 0.7), 1.2),
    );
  }
}
