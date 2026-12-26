import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flutter/animation.dart';
import 'package:words625/views/story/scene/engine/story_actor.dart';
import 'package:words625/views/story/scene/engine/story_palette.dart';
import 'package:words625/views/story/scene/engine/paint_kit.dart';

/// The wing of Naseema's blue door, hinged on the left of its stone frame.
class KochiBlueDoor extends StoryActor {
  KochiBlueDoor()
    : super(
        actorId: 'door',
        linkColor: StoryInk.teal,
        position: Vector2(190, 106),
        priority: -5,
      );

  double _progress = 0;
  double _duration = 0;

  @override
  Offset get glowCentre => const Offset(32, 48);

  @override
  double get glowRadius => 42;

  @override
  Vector2 get bubbleAnchor => Vector2(32, 18);

  @override
  double perform(String anim, double seconds) {
    if (anim != 'open' || _progress == 1) return 0;
    if (game.reducedMotion || seconds <= 0) {
      _progress = 1;
      return 0;
    }
    _duration = seconds;
    return seconds;
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (_duration > 0 && _progress < 1) {
      _progress = (_progress + dt / _duration).clamp(0.0, 1.0);
    }
  }

  @override
  void render(Canvas canvas) {
    final amount = Curves.easeInOutCubic.transform(_progress);
    final width = lerpDouble(64, 20, amount)!;
    final top = lerpDouble(0, 15, amount)!;
    final bottom = lerpDouble(99, 92, amount)!;
    canvas.drawPath(
      Path()
        ..moveTo(0, 0)
        ..lineTo(width, top)
        ..lineTo(width, bottom)
        ..lineTo(0, 99)
        ..close(),
      fillOf(StoryInk.teal),
    );
    final grain = fillOf(StoryInk.denim.withValues(alpha: 0.38))
      ..strokeWidth = 1.5;
    for (final fraction in [0.13, 0.3, 0.47, 0.64, 0.81, 0.98]) {
      canvas.drawLine(
        Offset(width * fraction, top * fraction + 5),
        Offset(width * fraction, lerpDouble(95, bottom - 4, fraction)!),
        grain,
      );
    }
    canvas.drawCircle(
      Offset(width * 0.86, lerpDouble(49, 53, amount)!),
      2.5,
      fillOf(StoryInk.marigold),
    );
    super.render(canvas);
  }
}
