import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:words625/views/story/scene/engine/idle_bit.dart';
import 'package:words625/views/story/scene/engine/paint_kit.dart';
import 'package:words625/views/story/scene/engine/story_palette.dart';

/// Which evening on the Mahanadi.
enum RiverGhat {
  /// `bg.mahanadi_ghat`: Dussehra night. Laterite steps, the wide dark
  /// river, the long bridge with its lights, drums somewhere far off.
  night,

  /// `bg.river_ghat_dawn`: Boita Bandana. Before sunrise, thousands of
  /// little boats of banana bark and paper, each carrying a lamp.
  boitaBandana,

  /// `bg.bali_jatra`: the fair on the river sand at Cuttack. Stalls under
  /// striped awnings, a giant wheel, bulbs on everything.
  baliJatra,
}

/// The bank of the Mahanadi at Cuttack.
class RiverGhatBackdrop extends PositionComponent {
  RiverGhatBackdrop(this.kind) : super(priority: -10);

  final RiverGhat kind;

  static const double ground = 224;

  late final Picture _picture = recordPicture(_paint);

  @override
  void render(Canvas canvas) => canvas.drawPicture(_picture);

  static final _laterite = Color.lerp(StoryInk.brick, StoryInk.khaki, 0.35)!;
  static final _lateriteShade = Color.lerp(_laterite, StoryInk.ink, 0.25)!;

  bool get _dark => kind != RiverGhat.boitaBandana;

  Color _tone(Color c) => _dark ? Color.lerp(c, storyNightSky, 0.55)! : c;

  void _paint(Canvas canvas) {
    _sky(canvas);
    _farBank(canvas);
    _river(canvas);
    if (kind == RiverGhat.baliJatra) {
      _fair(canvas);
    } else {
      _steps(canvas);
    }
    if (kind == RiverGhat.boitaBandana) _shoreLamps(canvas);
  }

  void _sky(Canvas canvas) {
    final colors = switch (kind) {
      RiverGhat.night => [
        storyNightSky,
        Color.lerp(storyNightSky, StoryInk.teal, 0.25)!,
      ],
      RiverGhat.boitaBandana => [
        Color.lerp(storyDawnPink, StoryInk.teal, 0.3)!,
        storyDawnPink,
        storyDawnGold,
      ],
      RiverGhat.baliJatra => [
        Color.lerp(storyNightSky, StoryInk.brick, 0.2)!,
        Color.lerp(storyNightSky, StoryInk.marigold, 0.35)!,
      ],
    };
    canvas.drawRect(
      const Rect.fromLTWH(0, 0, storyWorldWidth, 140),
      Paint()
        ..shader = Gradient.linear(
          Offset.zero,
          const Offset(0, 140),
          colors,
          colors.length == 3 ? const [0, 0.55, 1] : null,
        ),
    );
    if (kind == RiverGhat.boitaBandana) {
      // The sun, just about to clear the far bank.
      canvas.drawCircle(const Offset(300, 122), 16, fillOf(StoryInk.marigold));
    } else {
      for (final (x, y) in [
        (40.0, 20.0),
        (130.0, 34.0),
        (250.0, 16.0),
        (350.0, 40.0),
      ]) {
        canvas.drawCircle(
          Offset(x, y),
          0.9,
          fillOf(StoryInk.paper.withValues(alpha: 0.7)),
        );
      }
    }
  }

  /// Trees and the long bridge on the far bank.
  void _farBank(Canvas canvas) {
    final trees = fillOf(_tone(StoryInk.leafShade));
    canvas.drawRect(const Rect.fromLTRB(0, 124, storyWorldWidth, 134), trees);
    for (var i = 0; i < 16; i++) {
      canvas.drawCircle(Offset(i * 27.0 + 8, 124), 9 + (i % 3) * 2.0, trees);
    }
    // The bridge: a deck on low arches, lamps along it.
    final deck = fillOf(_tone(StoryInk.shutter));
    canvas.drawRect(const Rect.fromLTRB(0, 112, storyWorldWidth, 116), deck);
    for (var x = 0.0; x < storyWorldWidth; x += 40) {
      canvas.drawArc(
        Rect.fromLTWH(x, 112, 40, 22),
        math.pi,
        math.pi,
        false,
        strokeOf(deck.color, 2),
      );
      if (_dark) {
        canvas.drawCircle(Offset(x + 20, 108), 1.6, fillOf(storyLampLight));
      }
    }
  }

  void _river(Canvas canvas) {
    final water = switch (kind) {
      RiverGhat.boitaBandana => Color.lerp(storyDawnPink, StoryInk.teal, 0.45)!,
      _ => Color.lerp(storyNightSky, StoryInk.teal, 0.45)!,
    };
    canvas.drawRect(
      const Rect.fromLTRB(0, 134, storyWorldWidth, 196),
      fillOf(water),
    );
    final glint = strokeOf(
      StoryInk.paper.withValues(alpha: _dark ? 0.2 : 0.45),
      1.2,
    );
    for (var i = 0; i < 16; i++) {
      final x = (i * 67 % 390).toDouble();
      final y = 140.0 + (i * 13 % 52);
      canvas.drawLine(Offset(x, y), Offset(x + 10 + (i % 4) * 4, y), glint);
    }
    if (kind == RiverGhat.night) {
      // A procession's lights far up the bank: the immersion on its way.
      for (var i = 0; i < 10; i++) {
        canvas.drawCircle(
          Offset(320 + i * 7.0, 128 - (i % 2) * 2),
          1.6,
          fillOf(storyLampLight),
        );
      }
    }
  }

  /// Laterite steps down to the water.
  void _steps(Canvas canvas) {
    for (var i = 0; i < 4; i++) {
      final y = 196.0 + i * 9;
      canvas.drawRect(
        Rect.fromLTRB(0, y, storyWorldWidth, y + 9),
        fillOf(_tone(i.isEven ? _laterite : _lateriteShade)),
      );
    }
    canvas.drawRect(
      const Rect.fromLTRB(0, ground + 8, storyWorldWidth, storyWorldHeight),
      fillOf(_tone(_laterite)),
    );
    // A little shrine at the top of the steps, its lamp lit.
    canvas.drawRect(
      const Rect.fromLTRB(356, 170, 388, 200),
      fillOf(_tone(StoryInk.paper)),
    );
    canvas.drawPath(
      Path()
        ..moveTo(352, 170)
        ..lineTo(372, 150)
        ..lineTo(392, 170)
        ..close(),
      fillOf(_tone(StoryInk.brick)),
    );
    canvas.drawCircle(const Offset(372, 188), 3, fillOf(storyLampLight));
  }

  /// Lamps in clay dishes all along the bank.
  void _shoreLamps(Canvas canvas) {
    for (var i = 0; i < 18; i++) {
      final x = 10 + i * 22.0;
      canvas.drawOval(
        Rect.fromCenter(center: Offset(x, 199), width: 8, height: 3),
        fillOf(StoryInk.brickShade),
      );
      canvas.drawCircle(Offset(x, 196), 1.8, fillOf(storyLampLight));
    }
  }

  /// Bali Jatra: stalls on the sand, a giant wheel against the sky.
  void _fair(Canvas canvas) {
    canvas.drawRect(
      const Rect.fromLTRB(0, 150, storyWorldWidth, storyWorldHeight),
      fillOf(Color.lerp(StoryInk.khaki, storyNightSky, 0.4)!),
    );
    // The giant wheel.
    const c = Offset(330, 92);
    canvas.drawCircle(
      c,
      58,
      strokeOf(StoryInk.paper.withValues(alpha: 0.8), 2),
    );
    for (var i = 0; i < 12; i++) {
      final a = i * math.pi / 6;
      final p = c + Offset(math.cos(a), math.sin(a)) * 58;
      canvas.drawLine(c, p, strokeOf(StoryInk.paper.withValues(alpha: 0.4), 1));
      canvas.drawRect(
        Rect.fromCenter(center: p.translate(0, 6), width: 9, height: 8),
        fillOf([StoryInk.brick, StoryInk.marigold, StoryInk.teal][i % 3]),
      );
      canvas.drawCircle(p, 1.8, fillOf(storyLampLight));
    }
    canvas.drawLine(
      c,
      const Offset(300, 186),
      strokeOf(StoryInk.paper.withValues(alpha: 0.7), 2.4),
    );
    canvas.drawLine(
      c,
      const Offset(360, 186),
      strokeOf(StoryInk.paper.withValues(alpha: 0.7), 2.4),
    );
    // Stalls under striped awnings: toys, sweets, little painted boats.
    for (final (x, w, stripe) in [
      (10.0, 90.0, StoryInk.brick),
      (108.0, 80.0, StoryInk.teal),
      (196.0, 86.0, StoryInk.marigoldShade),
    ]) {
      canvas.drawRect(
        Rect.fromLTRB(x, 150, x + w, 196),
        fillOf(Color.lerp(StoryInk.interior, storyLampLight, 0.25)!),
      );
      for (var i = 0; i < (w / 10).floor(); i++) {
        canvas.drawRect(
          Rect.fromLTWH(x + i * 10.0, 136, 10, 14),
          fillOf(i.isEven ? stripe : StoryInk.paper),
        );
      }
      for (var i = 0; i < (w / 10).floor(); i++) {
        canvas.drawCircle(
          Offset(x + 5 + i * 10.0, 150),
          4.8,
          fillOf(i.isEven ? stripe : StoryInk.paper),
        );
      }
      // Toy boats on the counter.
      for (var i = 0; i < 3; i++) {
        final bx = x + 14 + i * (w / 3.4);
        canvas.drawPath(
          Path()
            ..moveTo(bx - 9, 176)
            ..lineTo(bx + 9, 176)
            ..lineTo(bx + 6, 182)
            ..lineTo(bx - 6, 182)
            ..close(),
          fillOf([StoryInk.marigold, StoryInk.brick, StoryInk.leaf][i]),
        );
        canvas.drawLine(
          Offset(bx, 176),
          Offset(bx, 164),
          strokeOf(StoryInk.ink, 1),
        );
        canvas.drawPath(
          Path()
            ..moveTo(bx, 164)
            ..lineTo(bx + 7, 172)
            ..lineTo(bx, 172)
            ..close(),
          fillOf(StoryInk.paper),
        );
      }
      canvas.drawRect(
        Rect.fromLTRB(x, 182, x + w, 196),
        fillOf(StoryInk.brickShade),
      );
    }
    // Strings of bulbs over everything.
    for (var i = 0; i < 40; i++) {
      final x = i * 10.0 + 4;
      final y = 20 + math.sin(i / 39 * math.pi) * 26;
      canvas.drawCircle(
        Offset(x, y),
        1.8,
        fillOf([storyLampLight, StoryInk.brick, StoryInk.leaf][i % 3]),
      );
    }
  }
}

/// The little boats: lamps rocking on the water, drifting out a little.
class FloatingLamps extends IdleBit {
  FloatingLamps()
    : super(seconds: 3, chance: 1, position: Vector2.zero(), priority: -6);

  static final _boats = [
    for (var i = 0; i < 22; i++)
      (
        12.0 + (i * 53 % 330),
        150.0 + (i * 17 % 40),
        [StoryInk.leaf, StoryInk.paper, StoryInk.marigold][i % 3],
      ),
  ];

  @override
  void render(Canvas canvas) {
    for (final (i, (x, y, color)) in _boats.indexed) {
      final rock = math.sin(t * math.pi * 2 + i) * 1.2;
      final drift = t * 3;
      final at = Offset(x + drift, y + rock);
      final size = 0.7 + (y - 150) / 80;
      canvas.drawPath(
        Path()
          ..moveTo(at.dx - 7 * size, at.dy)
          ..lineTo(at.dx + 7 * size, at.dy)
          ..lineTo(at.dx + 4 * size, at.dy + 4 * size)
          ..lineTo(at.dx - 4 * size, at.dy + 4 * size)
          ..close(),
        fillOf(color),
      );
      final flicker = 1 + 0.25 * math.sin(t * 20 + i * 2);
      canvas.drawCircle(
        at.translate(0, -2 * size),
        2.2 * size * flicker,
        fillOf(storyLampLight),
      );
      canvas.drawCircle(
        at.translate(0, -2 * size),
        6 * size,
        fillOf(storyLampLight.withValues(alpha: 0.18)),
      );
      canvas.drawLine(
        at.translate(-4 * size, 6 * size),
        at.translate(4 * size, 6 * size),
        strokeOf(storyLampLight.withValues(alpha: 0.4), 1),
      );
    }
  }
}
