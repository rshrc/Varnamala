import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:words625/views/story/scene/engine/idle_bit.dart';
import 'package:words625/views/story/scene/engine/paint_kit.dart';
import 'package:words625/views/story/scene/engine/story_palette.dart';

/// `bg.kalinga_stadium`: the hockey stadium in Bhubaneswar. Blue turf with
/// white lines, a goal net, tiered stands with a crowd in them, and four
/// floodlight towers already burning in the late afternoon.
class KalingaStadiumBackdrop extends PositionComponent {
  KalingaStadiumBackdrop() : super(priority: -10);

  static const double ground = 226;

  late final Picture _picture = recordPicture(_paint);

  @override
  void render(Canvas canvas) => canvas.drawPicture(_picture);

  static final _turf = Color.lerp(
    StoryInk.teal,
    const Color(0xFF2E6FD0),
    0.55,
  )!;
  static final _turfShade = Color.lerp(_turf, StoryInk.ink, 0.15)!;
  static final _concrete = Color.lerp(StoryInk.paper, StoryInk.ink, 0.18)!;

  void _paint(Canvas canvas) {
    canvas.drawRect(
      const Rect.fromLTWH(0, 0, storyWorldWidth, 120),
      Paint()
        ..shader = Gradient.linear(Offset.zero, const Offset(0, 120), [
          StoryInk.skyline,
          storyDawnGold,
        ]),
    );
    _stands(canvas);
    _floodlights(canvas);
    _turfAndLines(canvas);
    _goal(canvas);
  }

  /// Three tiers of seats, orange and blue, with people dotted through them.
  void _stands(Canvas canvas) {
    final random = math.Random(8);
    canvas.drawPath(
      Path()
        ..moveTo(0, 60)
        ..lineTo(storyWorldWidth, 70)
        ..lineTo(storyWorldWidth, 150)
        ..lineTo(0, 150)
        ..close(),
      fillOf(_concrete),
    );
    for (var tier = 0; tier < 3; tier++) {
      final y = 72.0 + tier * 26;
      canvas.drawRect(
        Rect.fromLTRB(0, y, storyWorldWidth, y + 20),
        fillOf(
          tier == 1
              ? StoryInk.marigold
              : Color.lerp(_turf, StoryInk.paper, 0.2)!,
        ),
      );
      for (var i = 0; i < 70; i++) {
        if (random.nextDouble() < 0.45) continue;
        final x = i * 5.8 + random.nextDouble() * 3;
        canvas.drawCircle(
          Offset(x, y + 8 + random.nextDouble() * 6),
          2.1,
          fillOf(
            [
              StoryInk.skinDeep,
              StoryInk.skinWarm,
              StoryInk.brick,
              StoryInk.paper,
              StoryInk.ink,
            ][i % 5],
          ),
        );
      }
      canvas.drawRect(
        Rect.fromLTRB(0, y + 20, storyWorldWidth, y + 26),
        fillOf(_concrete),
      );
    }
    // The roof's leading edge.
    canvas.drawPath(
      Path()
        ..moveTo(0, 50)
        ..lineTo(storyWorldWidth, 60)
        ..lineTo(storyWorldWidth, 66)
        ..lineTo(0, 58)
        ..close(),
      fillOf(StoryInk.paper),
    );
    // Advertising boards along the turf, plain colour blocks.
    for (var i = 0; i < 10; i++) {
      canvas.drawRect(
        Rect.fromLTWH(i * 40.0, 150, 40, 12),
        fillOf(
          [StoryInk.brick, StoryInk.paper, StoryInk.teal, StoryInk.marigold][i %
              4],
        ),
      );
    }
  }

  void _floodlights(Canvas canvas) {
    for (final x in [30.0, 370.0]) {
      canvas.drawLine(Offset(x, 8), Offset(x, 70), strokeOf(StoryInk.ink, 2.4));
      canvas.drawRect(
        Rect.fromCenter(center: Offset(x, 8), width: 34, height: 14),
        fillOf(StoryInk.ink),
      );
      for (var r = 0; r < 2; r++) {
        for (var c = 0; c < 4; c++) {
          canvas.drawCircle(
            Offset(x - 12 + c * 8.0, 5 + r * 6.0),
            2.2,
            fillOf(storyFlameCore),
          );
        }
      }
      canvas.drawCircle(
        Offset(x, 8),
        40,
        Paint()
          ..shader = Gradient.radial(Offset(x, 8), 40, [
            storyFlameCore.withValues(alpha: 0.5),
            storyFlameCore.withValues(alpha: 0),
          ]),
      );
    }
  }

  void _turfAndLines(Canvas canvas) {
    canvas.drawRect(
      const Rect.fromLTRB(0, 162, storyWorldWidth, storyWorldHeight),
      fillOf(_turf),
    );
    // Mown stripes.
    for (var i = 0; i < 6; i++) {
      if (i.isOdd) continue;
      canvas.drawRect(
        Rect.fromLTWH(i * 70.0 - 20, 162, 70, 98),
        fillOf(_turfShade),
      );
    }
    final line = strokeOf(StoryInk.paper.withValues(alpha: 0.9), 1.6);
    canvas.drawLine(
      const Offset(0, 176),
      const Offset(storyWorldWidth, 176),
      line,
    );
    canvas.drawLine(
      const Offset(200, 162),
      const Offset(200, storyWorldHeight),
      line,
    );
    canvas.drawArc(
      const Rect.fromLTWH(310, 176, 160, 80),
      math.pi,
      math.pi * 0.5,
      false,
      line,
    );
  }

  /// The goal, at the right: white posts and a sagging net.
  void _goal(Canvas canvas) {
    final post = strokeOf(StoryInk.paper, 2.4);
    canvas.drawLine(const Offset(352, 176), const Offset(352, 146), post);
    canvas.drawLine(const Offset(396, 180), const Offset(396, 146), post);
    canvas.drawLine(const Offset(352, 146), const Offset(396, 146), post);
    final net = strokeOf(StoryInk.paper.withValues(alpha: 0.4), 0.7);
    for (var x = 356.0; x < 396; x += 5) {
      canvas.drawLine(Offset(x, 146), Offset(x + 2, 178), net);
    }
    for (var y = 150.0; y < 178; y += 5) {
      canvas.drawLine(Offset(352, y), Offset(396, y + 1), net);
    }
    // A ball by the post.
    canvas.drawCircle(const Offset(340, 236), 3.2, fillOf(StoryInk.paper));
  }
}

/// Flags in the stands, waved now and then.
class StandFlags extends IdleBit {
  StandFlags()
    : super(seconds: 1.6, chance: 0.8, position: Vector2.zero(), priority: -6);

  @override
  void render(Canvas canvas) {
    for (final (i, x) in [62.0, 150.0, 238.0, 318.0].indexed) {
      final sway = math.sin(t * math.pi * 4 + i) * (t > 0 ? 6 : 1);
      canvas.drawLine(
        Offset(x, 108),
        Offset(x + sway * 0.4, 88),
        strokeOf(StoryInk.ink, 1),
      );
      canvas.drawPath(
        Path()
          ..moveTo(x + sway * 0.4, 88)
          ..lineTo(x + 14 + sway, 91)
          ..lineTo(x + sway * 0.4, 96)
          ..close(),
        fillOf(
          [StoryInk.marigold, StoryInk.paper, StoryInk.leaf, StoryInk.brick][i],
        ),
      );
    }
  }
}
