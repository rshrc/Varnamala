import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:words625/views/story/scene/engine/story_actor.dart';
import 'package:words625/views/story/scene/engine/story_palette.dart';
import 'package:words625/views/story/scene/engine/paint_kit.dart';

/// One clay lamp that Dev lights: dark until `light`, then a flame that
/// grows and steadies, brighter than the rest because it is his.
class Diya extends StoryActor {
  Diya({required super.actorId, required Vector2 at})
    : super(linkColor: StoryInk.marigold, position: at, priority: 92);

  double _lit = -1;
  double _clock = 0;

  @override
  Offset get glowCentre => const Offset(0, -6);
  @override
  double get glowRadius => 18;
  @override
  Vector2 get bubbleAnchor => Vector2(0, -20);

  @override
  double perform(String anim, double seconds) {
    if (anim == 'light') {
      _lit = game.reducedMotion ? 1 : 0;
      return 1.6;
    }
    return 0;
  }

  @override
  void update(double dt) {
    super.update(dt);
    _clock += dt;
    if (_lit >= 0 && _lit < 1) _lit = math.min(1, _lit + dt / 1.2);
  }

  @override
  void render(Canvas canvas) {
    canvas.drawPath(
      Path()
        ..moveTo(-7, -2)
        ..quadraticBezierTo(0, 6, 7, -2)
        ..close(),
      fillOf(StoryInk.brick),
    );
    canvas.drawPath(
      Path()
        ..moveTo(-7, -2)
        ..lineTo(7, -2)
        ..lineTo(9, -4)
        ..close(),
      fillOf(StoryInk.brickShade),
    );
    if (_lit < 0) return;
    final grow = StoryEase.easeOut(_lit);
    final flicker = 0.9 + 0.1 * math.sin(_clock * 14);
    canvas.drawCircle(
      const Offset(0, -8),
      22 * grow,
      fillOf(storyLampLight.withValues(alpha: 0.3)),
    );
    canvas.drawPath(
      Path()
        ..moveTo(-3, -3)
        ..quadraticBezierTo(0, -17 * grow * flicker, 3, -3)
        ..close(),
      fillOf(storyLampLight),
    );
    canvas.drawCircle(const Offset(0, -6), 1.6 * grow, fillOf(storyFlameCore));
  }
}

/// Fireworks over the city. `burst` opens one shell; `rocket` sends one up
/// first, a whistle of a trail, then opens it; `show` lets off a few.
class Fireworks extends StoryActor {
  Fireworks({
    required super.actorId,
    this.sky = const Rect.fromLTRB(20, 10, 380, 90),
  }) : super(
         linkColor: StoryInk.marigold,
         position: Vector2.zero(),
         priority: -7,
       );

  final Rect sky;
  final List<_Shell> _shells = [];
  int _fired = 0;

  @override
  Offset get glowCentre => sky.center;
  @override
  double get glowRadius => 40;
  @override
  Vector2 get bubbleAnchor => Vector2(sky.center.dx, sky.bottom);

  Offset _spot(int n) => Offset(
    sky.left + ((n * 131 + 47) % sky.width.toInt()),
    sky.top + ((n * 71 + 13) % sky.height.toInt()),
  );

  static const _colours = [
    StoryInk.marigold,
    StoryInk.brick,
    StoryInk.teal,
    storyFlameCore,
    StoryInk.leaf,
  ];

  @override
  double perform(String anim, double seconds) {
    if (game.reducedMotion) return 0;
    switch (anim) {
      case 'burst':
        _shells.add(_Shell(_spot(_fired), _colours[_fired % 5], delay: 0));
        _fired++;
        return 1.6;
      case 'rocket':
        _shells.add(
          _Shell(
            _spot(_fired),
            _colours[_fired % 5],
            delay: 0,
            rise: 0.9,
            big: true,
          ),
        );
        _fired++;
        return 2.6;
      case 'show':
        for (var i = 0; i < 5; i++) {
          _shells.add(
            _Shell(_spot(_fired), _colours[_fired % 5], delay: i * 0.45),
          );
          _fired++;
        }
        return 4.0;
    }
    return 0;
  }

  @override
  void update(double dt) {
    super.update(dt);
    for (final shell in _shells) {
      shell.t += dt;
    }
    _shells.removeWhere((s) => s.t > s.delay + s.rise + 1.6);
  }

  @override
  void render(Canvas canvas) {
    for (final shell in _shells) {
      final t = shell.t - shell.delay;
      if (t < 0) continue;
      if (t < shell.rise) {
        // The rocket climbing, a trail of sparks behind it.
        final p = t / shell.rise;
        final from = Offset(shell.at.dx - 20, sky.bottom + 80);
        final at = Offset.lerp(from, shell.at, StoryEase.easeOut(p))!;
        canvas.drawLine(
          at,
          Offset.lerp(from, at, 0.85)!,
          strokeOf(storyLampLight.withValues(alpha: 0.6), 1.4),
        );
        canvas.drawCircle(at, 1.8, fillOf(storyFlameCore));
        continue;
      }
      final b = (t - shell.rise) / 1.6;
      final radius =
          (shell.big ? 46 : 30) * StoryEase.easeOut(math.min(1, b * 1.6));
      final fade = (1 - b).clamp(0.0, 1.0);
      if (b < 0.15) {
        canvas.drawCircle(
          shell.at,
          radius * 1.2,
          fillOf(shell.colour.withValues(alpha: 0.25 * (1 - b / 0.15))),
        );
      }
      final spark = strokeOf(shell.colour.withValues(alpha: fade), 1.4);
      for (var i = 0; i < 18; i++) {
        final a = i * math.pi / 9;
        final d = Offset(math.cos(a), math.sin(a) + b * 0.4);
        canvas.drawLine(
          shell.at + d * radius * 0.7,
          shell.at + d * radius,
          spark,
        );
      }
    }
  }
}

class _Shell {
  _Shell(
    this.at,
    this.colour, {
    required this.delay,
    this.rise = 0,
    this.big = false,
  });

  final Offset at;
  final Color colour;
  final double delay;
  final double rise;
  final bool big;
  double t = 0;
}
