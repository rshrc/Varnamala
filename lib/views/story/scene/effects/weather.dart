import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:words625/views/story/scene/engine/story_actor.dart';
import 'package:words625/views/story/scene/engine/story_palette.dart';
import 'package:words625/views/story/scene/engine/paint_kit.dart';

/// Rain, falling across the whole picture. Starts at full strength, or -
/// for `prop.rain_coming` - clear, until cues darken the sky and start it.
class RainOverlay extends StoryActor {
  RainOverlay({required super.actorId, bool falling = true})
    : _rain = falling ? 1 : 0,
      _dark = falling ? 1 : 0,
      super(linkColor: StoryInk.teal, position: Vector2.zero(), priority: 80);

  double _rain;
  double _dark;
  // Targets start where the rain starts. Set here rather than on mount: a
  // cue on a scene's first beat can arrive before the overlay is mounted.
  late double _rainTarget = _rain;
  late double _darkTarget = _dark;

  late final Picture _streaks = recordPicture((canvas) {
    final random = math.Random(11);
    final streak = Paint()
      ..color = const Color(0xFFFFFFFF).withValues(alpha: 0.55)
      ..strokeWidth = 1
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 170; i++) {
      final x = random.nextDouble() * (storyWorldWidth + 60) - 30;
      final y = random.nextDouble() * storyWorldHeight;
      final len = 6 + random.nextDouble() * 8;
      canvas.drawLine(Offset(x, y), Offset(x - len * 0.35, y + len), streak);
    }
  });

  @override
  Offset get glowCentre => const Offset(200, 130);

  @override
  double get glowRadius => 0;

  @override
  Vector2 get bubbleAnchor => Vector2(200, 40);

  @override
  double perform(String anim, double seconds) {
    switch (anim) {
      case 'darken':
        _darkTarget = 1;
        if (game.reducedMotion) _dark = 1;
        return seconds + 0.1;
      case 'start':
        _rainTarget = 1;
        _darkTarget = 1;
        if (game.reducedMotion) _rain = _dark = 1;
        return seconds + 0.1;
    }
    return 0;
  }

  @override
  void update(double dt) {
    super.update(dt);
    _rain = _approach(_rain, _rainTarget, dt);
    _dark = _approach(_dark, _darkTarget, dt);
  }

  static double _approach(double value, double target, double dt) =>
      value < target ? math.min(target, value + dt) : value;

  @override
  void render(Canvas canvas) {
    if (_dark > 0) {
      canvas.drawRect(
        const Rect.fromLTWH(0, 0, storyWorldWidth, storyWorldHeight),
        Paint()
          ..color = Color.lerp(
            StoryInk.ink,
            StoryInk.teal,
            0.4,
          )!.withValues(alpha: 0.28 * _dark),
      );
    }
    if (_rain > 0) {
      canvas.saveLayer(
        const Rect.fromLTWH(0, 0, storyWorldWidth, storyWorldHeight),
        Paint()..color = Color.fromRGBO(0, 0, 0, _rain),
      );
      canvas.drawPicture(_streaks);
      canvas.restore();
    }
  }
}
