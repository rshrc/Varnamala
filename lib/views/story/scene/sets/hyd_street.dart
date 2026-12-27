import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:words625/views/story/scene/engine/idle_bit.dart';
import 'package:words625/views/story/scene/engine/paint_kit.dart';
import 'package:words625/views/story/scene/engine/story_palette.dart';

/// Which Hyderabad street.
enum HydStreet {
  /// `bg.hyd_rain_traffic`: a monsoon jam on the way home from Hitech City,
  /// and a tea cart under a plastic sheet.
  rainTraffic,

  /// `bg.hyd_flood_street`: the night the roads become rivers. One light
  /// burning toward the Charminar.
  flood,

  /// `bg.bonalu_street`: the lane to the Mahankali temple on Bonalu Sunday.
  bonalu,
}

/// The streets of Simran's Hyderabad.
class HydStreetBackdrop extends PositionComponent {
  HydStreetBackdrop(this.kind) : super(priority: -10);

  final HydStreet kind;

  static const double ground = 222;

  late final Picture _picture = recordPicture(_paint);

  @override
  void render(Canvas canvas) => canvas.drawPicture(_picture);

  void _paint(Canvas canvas) {
    switch (kind) {
      case HydStreet.rainTraffic:
        _sky(canvas, [
          Color.lerp(StoryInk.skyline, StoryInk.ink, 0.35)!,
          Color.lerp(StoryInk.skyline, StoryInk.ink, 0.15)!,
        ]);
        _towers(canvas, Color.lerp(StoryInk.skyline, StoryInk.ink, 0.3)!);
        _road(canvas, wet: true);
        _traffic(canvas);
        _teaCart(canvas);
      case HydStreet.flood:
        _sky(canvas, [
          storyNightSky,
          Color.lerp(storyNightSky, StoryInk.teal, 0.3)!,
        ]);
        _oldCity(canvas, night: true);
        _road(canvas, wet: true);
        _drowned(canvas);
      case HydStreet.bonalu:
        _sky(canvas, [StoryInk.skylineWindow, storyDawnGold]);
        _oldCity(canvas, night: false);
        _temple(canvas);
        _road(canvas, wet: false);
        _bonaluStreet(canvas);
    }
  }

  void _sky(Canvas canvas, List<Color> colors) {
    canvas.drawRect(
      const Rect.fromLTWH(0, 0, storyWorldWidth, ground),
      Paint()
        ..shader = Gradient.linear(
          Offset.zero,
          const Offset(0, ground),
          colors,
        ),
    );
  }

  /// Hitech City's glass towers, far off in the rain.
  void _towers(Canvas canvas, Color color) {
    for (final (x, w, h) in [
      (10.0, 40.0, 120.0),
      (58.0, 30.0, 150.0),
      (200.0, 46.0, 132.0),
      (256.0, 34.0, 170.0),
      (300.0, 52.0, 110.0),
      (360.0, 36.0, 140.0),
    ]) {
      canvas.drawRect(Rect.fromLTWH(x, 182 - h, w, h), fillOf(color));
      for (var y = 182 - h + 8; y < 176; y += 10) {
        canvas.drawLine(
          Offset(x + 4, y),
          Offset(x + w - 4, y),
          strokeOf(StoryInk.paper.withValues(alpha: 0.18), 1),
        );
      }
    }
  }

  /// Old-city rooftops: flat roofs, little domes, a mosque minaret, and
  /// the Charminar's four towers away to the right.
  void _oldCity(Canvas canvas, {required bool night}) {
    final wall = fillOf(
      night
          ? Color.lerp(storyNightSky, StoryInk.ink, 0.3)!
          : Color.lerp(StoryInk.khaki, StoryInk.paper, 0.3)!,
    );
    final shade = fillOf(
      night
          ? Color.lerp(storyNightSky, StoryInk.ink, 0.55)!
          : StoryInk.khakiShade,
    );
    for (final (x, w, h) in [
      (0.0, 70.0, 64.0),
      (68.0, 54.0, 84.0),
      (120.0, 62.0, 58.0),
      (300.0, 50.0, 70.0),
      (348.0, 52.0, 92.0),
    ]) {
      canvas.drawRect(Rect.fromLTWH(x, 182 - h, w, h), wall);
      canvas.drawRect(Rect.fromLTWH(x, 182 - h, w, 4), shade);
      for (var i = 0; i < (w / 18).floor(); i++) {
        canvas.drawRect(
          Rect.fromLTWH(x + 6 + i * 18, 182 - h + 14, 8, 12),
          night ? fillOf(storyLampLight.withValues(alpha: 0.25)) : shade,
        );
      }
    }
    canvas.drawOval(const Rect.fromLTRB(84, 86, 106, 104), shade);
    // The Charminar, small and far.
    final far = fillOf(
      night
          ? Color.lerp(storyNightSky, StoryInk.paper, 0.2)!
          : StoryInk.khakiShade,
    );
    canvas.drawRect(const Rect.fromLTRB(222, 132, 270, 182), far);
    for (final mx in [220.0, 272.0]) {
      canvas.drawRect(Rect.fromLTRB(mx - 3, 96, mx + 3, 182), far);
      canvas.drawOval(Rect.fromLTRB(mx - 4, 88, mx + 4, 98), far);
    }
    if (night) {
      // The one window still lit: Salim bhai's café, on its generator.
      canvas.drawCircle(
        const Offset(246, 172),
        18,
        fillOf(storyLampLight.withValues(alpha: 0.2)),
      );
      canvas.drawRect(
        const Rect.fromLTRB(240, 166, 252, 178),
        fillOf(storyLampLight),
      );
    }
  }

  void _road(Canvas canvas, {required bool wet}) {
    canvas.drawRect(
      const Rect.fromLTRB(0, 182, storyWorldWidth, storyWorldHeight),
      fillOf(StoryInk.road),
    );
    canvas.drawRect(
      const Rect.fromLTRB(0, ground - 6, storyWorldWidth, storyWorldHeight),
      fillOf(StoryInk.footpath),
    );
    if (!wet) return;
    final sheen = strokeOf(StoryInk.paper.withValues(alpha: 0.25), 1.2);
    for (var i = 0; i < 12; i++) {
      final x = (i * 61 % 380).toDouble();
      final y = 190.0 + (i * 7 % 22);
      canvas.drawLine(Offset(x, y), Offset(x + 18, y), sheen);
    }
  }

  /// Cars nose to tail, brake lights on.
  void _traffic(Canvas canvas) {
    for (final (x, color) in [
      (150.0, StoryInk.brick),
      (214.0, StoryInk.paper),
      (282.0, StoryInk.teal),
      (346.0, StoryInk.marigold),
    ]) {
      canvas.drawRRect(
        RRect.fromLTRBR(x, 186, x + 54, 206, const Radius.circular(6)),
        fillOf(color),
      );
      canvas.drawRRect(
        RRect.fromLTRBR(x + 10, 176, x + 42, 190, const Radius.circular(5)),
        fillOf(Color.lerp(color, StoryInk.ink, 0.15)!),
      );
      canvas.drawRect(
        Rect.fromLTRB(x + 14, 179, x + 38, 187),
        fillOf(StoryInk.windshield),
      );
      canvas.drawCircle(Offset(x + 3, 196), 3, fillOf(const Color(0xFFFF5A4A)));
      canvas.drawCircle(
        Offset(x + 3, 196),
        8,
        fillOf(const Color(0xFFFF5A4A).withValues(alpha: 0.25)),
      );
      for (final wx in [x + 12, x + 42]) {
        canvas.drawCircle(Offset(wx, 207), 5, fillOf(StoryInk.ink));
      }
    }
  }

  /// A tea cart with a plastic sheet roped over it, where two people wait
  /// out the rain.
  void _teaCart(Canvas canvas) {
    final sheet = fillOf(StoryInk.teal.withValues(alpha: 0.85));
    canvas.drawPath(
      Path()
        ..moveTo(10, 90)
        ..lineTo(140, 80)
        ..lineTo(146, 100)
        ..lineTo(6, 108)
        ..close(),
      sheet,
    );
    canvas.drawLine(
      const Offset(16, 104),
      const Offset(16, 222),
      strokeOf(StoryInk.ink, 2.4),
    );
    canvas.drawLine(
      const Offset(138, 96),
      const Offset(138, 222),
      strokeOf(StoryInk.ink, 2.4),
    );
    // Drips off the sheet's edge.
    for (var x = 12.0; x < 144; x += 14) {
      canvas.drawLine(
        Offset(x, 106 - x * 0.06),
        Offset(x, 114 - x * 0.06),
        strokeOf(StoryInk.paper.withValues(alpha: 0.6), 1),
      );
    }
    // The cart: a box on two wheels, a kettle on a stove.
    canvas.drawRect(
      const Rect.fromLTRB(26, 150, 120, 190),
      fillOf(StoryInk.brick),
    );
    canvas.drawRect(
      const Rect.fromLTRB(22, 146, 124, 151),
      fillOf(StoryInk.paper),
    );
    canvas.drawCircle(const Offset(44, 200), 10, strokeOf(StoryInk.ink, 3));
    canvas.drawCircle(const Offset(104, 200), 10, strokeOf(StoryInk.ink, 3));
    canvas.drawRRect(
      RRect.fromLTRBR(88, 128, 110, 146, const Radius.circular(5)),
      fillOf(Color.lerp(StoryInk.paper, StoryInk.ink, 0.3)!),
    );
    for (var i = 0; i < 4; i++) {
      canvas.drawRect(
        Rect.fromLTWH(36 + i * 9.0, 136, 6, 10),
        fillOf(StoryInk.marigoldShade),
      );
    }
  }

  /// The flood itself: a scooter up to its seat, an auto up to its doors.
  void _drowned(Canvas canvas) {
    canvas.drawRect(
      const Rect.fromLTRB(0, 176, storyWorldWidth, storyWorldHeight),
      fillOf(Color.lerp(StoryInk.khakiShade, storyNightSky, 0.55)!),
    );
    // A stranded auto, half under.
    canvas.drawPath(
      Path()
        ..moveTo(290, 190)
        ..lineTo(298, 150)
        ..quadraticBezierTo(326, 136, 360, 150)
        ..lineTo(366, 190)
        ..close(),
      fillOf(Color.lerp(StoryInk.leaf, storyNightSky, 0.35)!),
    );
    canvas.drawRect(
      const Rect.fromLTRB(296, 150, 364, 156),
      fillOf(Color.lerp(StoryInk.marigold, storyNightSky, 0.35)!),
    );
    // A scooter's handlebars and mirror just clearing the water.
    canvas.drawLine(
      const Offset(36, 172),
      const Offset(64, 168),
      strokeOf(StoryInk.ink, 3),
    );
    canvas.drawLine(
      const Offset(50, 170),
      const Offset(50, 186),
      strokeOf(StoryInk.ink, 3),
    );
    canvas.drawCircle(
      const Offset(66, 160),
      3,
      fillOf(Color.lerp(StoryInk.paper, storyNightSky, 0.4)!),
    );
    // Ripples.
    final ripple = strokeOf(StoryInk.paper.withValues(alpha: 0.22), 1);
    for (var i = 0; i < 18; i++) {
      final x = (i * 53 % 400).toDouble();
      final y = 182.0 + (i * 11 % 70);
      canvas.drawArc(
        Rect.fromCenter(center: Offset(x, y), width: 22, height: 4),
        0,
        math.pi,
        false,
        ripple,
      );
    }
  }

  /// The Mahankali temple's gate: whitewash, a saffron flag, neem leaves
  /// strung across the lane, and the lane itself dotted with turmeric.
  void _temple(Canvas canvas) {
    final white = fillOf(StoryInk.paper);
    final saffron = fillOf(StoryInk.marigold);
    canvas.drawRect(const Rect.fromLTRB(176, 82, 284, 184), white);
    // Stepped tower over the gate.
    for (var i = 0; i < 4; i++) {
      canvas.drawRect(
        Rect.fromLTRB(
          186.0 + i * 9,
          82.0 - (i + 1) * 13,
          274.0 - i * 9,
          84.0 - i * 13,
        ),
        i.isEven
            ? white
            : fillOf(Color.lerp(StoryInk.paper, StoryInk.marigold, 0.25)!),
      );
    }
    canvas.drawCircle(const Offset(230, 22), 5, saffron);
    canvas.drawLine(
      const Offset(230, 18),
      const Offset(230, 2),
      strokeOf(StoryInk.ink, 1.2),
    );
    canvas.drawPath(
      Path()
        ..moveTo(230, 2)
        ..lineTo(248, 7)
        ..lineTo(230, 12)
        ..close(),
      saffron,
    );
    // The gateway opening, red inside, with a brass lamp.
    canvas.drawPath(
      Path()
        ..moveTo(206, 184)
        ..lineTo(206, 128)
        ..quadraticBezierTo(230, 104, 254, 128)
        ..lineTo(254, 184)
        ..close(),
      fillOf(StoryInk.brick),
    );
    canvas.drawCircle(const Offset(230, 150), 6, fillOf(storyLampLight));
    canvas.drawRect(
      const Rect.fromLTRB(176, 120, 284, 125),
      fillOf(StoryInk.brickShade),
    );
    // Kumkum and turmeric stripes on the pillars.
    for (final x in [182.0, 270.0]) {
      for (var y = 132.0; y < 182; y += 10) {
        canvas.drawRect(Rect.fromLTWH(x, y, 8, 4), saffron);
        canvas.drawRect(Rect.fromLTWH(x, y + 4, 8, 3), fillOf(StoryInk.brick));
      }
    }
  }

  void _bonaluStreet(Canvas canvas) {
    // Neem toranam: a string sagging across the lane, leaves hanging off it.
    final string = strokeOf(StoryInk.ink.withValues(alpha: 0.5), 1);
    for (final y0 in [34.0, 60.0]) {
      final path = Path()..moveTo(0, y0);
      path.quadraticBezierTo(200, y0 + 30, 400, y0);
      canvas.drawPath(path, string);
      for (var i = 1; i < 26; i++) {
        final x = i * 16.0;
        final t = x / 400;
        final y = y0 + 60 * t * (1 - t); // the string's own curve
        canvas.drawOval(
          Rect.fromCenter(center: Offset(x, y + 6), width: 4, height: 10),
          fillOf(i % 3 == 0 ? StoryInk.marigold : StoryInk.leaf),
        );
      }
    }
    // Turmeric dots along the lane, and a few pots waiting by the wall.
    for (var i = 0; i < 20; i++) {
      canvas.drawCircle(
        Offset(10 + i * 20.0, 228 + (i % 2) * 6),
        2,
        fillOf(i.isEven ? StoryInk.marigold : StoryInk.brick),
      );
    }
    for (final x in [24.0, 50.0, 352.0, 376.0]) {
      _bonam(canvas, Offset(x, 214));
    }
  }

  /// A brass bonam: the pot smeared with turmeric, neem round its neck,
  /// a lamp on its lid.
  static void _bonam(Canvas canvas, Offset base) {
    final brass = Color.lerp(StoryInk.marigold, StoryInk.brick, 0.25)!;
    canvas.drawOval(
      Rect.fromCenter(center: base.translate(0, -8), width: 20, height: 18),
      fillOf(brass),
    );
    canvas.drawRect(
      Rect.fromCenter(center: base.translate(0, -18), width: 10, height: 4),
      fillOf(brass),
    );
    for (var i = 0; i < 5; i++) {
      canvas.drawOval(
        Rect.fromCenter(
          center: base.translate(-8 + i * 4.0, -15),
          width: 3,
          height: 7,
        ),
        fillOf(StoryInk.leaf),
      );
    }
    canvas.drawCircle(base.translate(0, -22), 2.2, fillOf(storyLampLight));
  }
}

/// Knee-deep water over everyone's legs: drawn in front of the people.
class KneeDeepWater extends IdleBit {
  KneeDeepWater()
    : super(seconds: 2.4, chance: 1, position: Vector2.zero(), priority: 50);

  @override
  void render(Canvas canvas) {
    final lap = math.sin(t * math.pi * 2) * 1.6;
    final top = HydStreetBackdrop.ground - 26 + lap;
    canvas.drawRect(
      Rect.fromLTRB(0, top, storyWorldWidth, storyWorldHeight),
      fillOf(
        Color.lerp(
          StoryInk.khakiShade,
          storyNightSky,
          0.5,
        )!.withValues(alpha: 0.82),
      ),
    );
    final crest = strokeOf(StoryInk.paper.withValues(alpha: 0.35), 1.2);
    for (var i = 0; i < 9; i++) {
      final x = i * 46.0 + lap * 3;
      canvas.drawArc(
        Rect.fromLTWH(x, top - 2, 30, 6),
        math.pi,
        math.pi,
        false,
        crest,
      );
    }
  }
}
