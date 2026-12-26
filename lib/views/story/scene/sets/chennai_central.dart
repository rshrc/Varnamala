import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:words625/views/story/scene/engine/idle_bit.dart';
import 'package:words625/views/story/scene/engine/story_actor.dart';
import 'package:words625/views/story/scene/engine/story_palette.dart';

/// `bg.chennai_central`: the station at noon. The red-brick front with its
/// white bands and rows of arches, the clock tower reading twelve, autos
/// waiting by the kerb, a tender-coconut cart, and the glare off everything.
class ChennaiCentralBackdrop extends PositionComponent {
  ChennaiCentralBackdrop() : super(priority: -10);

  late final Picture _picture = () {
    final recorder = PictureRecorder();
    _paint(Canvas(recorder));
    return recorder.endRecording();
  }();

  @override
  void render(Canvas canvas) => canvas.drawPicture(_picture);

  /// The station's red, a touch warmer than the palette brick.
  static final _brick = Color.lerp(StoryInk.brick, StoryInk.marigold, 0.12)!;
  static final _brickShade = Color.lerp(_brick, StoryInk.ink, 0.22)!;
  static const _trim = StoryInk.paper;
  static final _arch = Color.lerp(_brick, StoryInk.ink, 0.5)!;

  static void _paint(Canvas canvas) {
    // A white-hot sky, paler toward the sun.
    canvas.drawRect(
      const Rect.fromLTWH(0, 0, storyWorldWidth, storyWorldHeight),
      Paint()
        ..shader = Gradient.linear(const Offset(0, 0), const Offset(0, 190), [
          Color.lerp(StoryInk.paper, StoryInk.marigold, 0.22)!,
          StoryInk.paper,
        ]),
    );
    // The sun, high and merciless, with its glare.
    const sun = Offset(46, 34);
    canvas.drawCircle(
      sun,
      34,
      Paint()
        ..shader = Gradient.radial(sun, 34, [
          StoryInk.marigold.withValues(alpha: 0.35),
          StoryInk.marigold.withValues(alpha: 0),
        ]),
    );
    canvas.drawCircle(sun, 12, Paint()..color = storyFlameCore);

    _wings(canvas);
    _mainBlock(canvas);
    _sideTowers(canvas);
    _clockTower(canvas);
    _forecourt(canvas);
    _autos(canvas);
    _coconutCart(canvas);
  }

  /// Low wings at either end, receding.
  static void _wings(Canvas canvas) {
    for (final (left, right) in [(14.0, 74.0), (326.0, 386.0)]) {
      canvas.drawRect(
        Rect.fromLTRB(left, 128, right, 184),
        Paint()..color = _brickShade,
      );
      canvas.drawRect(
        Rect.fromLTRB(left, 128, right, 132),
        Paint()..color = _trim,
      );
      for (var x = left + 6; x < right - 8; x += 13) {
        _archWindow(canvas, x, 140, 7, 14);
        _archWindow(canvas, x, 162, 7, 14);
      }
    }
  }

  static void _mainBlock(Canvas canvas) {
    const block = Rect.fromLTRB(74, 98, 326, 184);
    canvas.drawRect(block, Paint()..color = _brick);
    // White string courses and the cornice.
    final trim = Paint()..color = _trim;
    canvas.drawRect(const Rect.fromLTRB(70, 94, 330, 99), trim);
    canvas.drawRect(const Rect.fromLTRB(74, 126, 326, 129), trim);
    canvas.drawRect(const Rect.fromLTRB(74, 154, 326, 157), trim);
    // Battlements along the top.
    for (var x = 74.0; x < 326; x += 10) {
      canvas.drawRect(Rect.fromLTWH(x, 89, 5, 5), trim);
    }
    // Two rows of arched windows, every one with its white surround.
    for (var x = 82.0; x < 318; x += 14) {
      if (x > 168 && x < 226) continue; // the tower's foot
      _archWindow(canvas, x, 106, 8, 16);
      _archWindow(canvas, x, 134, 8, 16);
    }
    // Shade under the cornice: the sun is overhead.
    canvas.drawRect(
      const Rect.fromLTRB(74, 99, 326, 103),
      Paint()..color = StoryInk.ink.withValues(alpha: 0.12),
    );
  }

  /// The corner towers, each topped with a small white dome and a finial.
  static void _sideTowers(Canvas canvas) {
    for (final cx in [86.0, 314.0]) {
      final tower = Rect.fromLTRB(cx - 14, 62, cx + 14, 184);
      canvas.drawRect(tower, Paint()..color = _brickShade);
      canvas.drawRect(
        Rect.fromLTRB(cx - 16, 60, cx + 16, 65),
        Paint()..color = _trim,
      );
      for (final y in [74.0, 102.0, 134.0]) {
        _archWindow(canvas, cx - 4, y, 8, 18);
      }
      // The dome and its spike.
      canvas.drawPath(
        Path()
          ..moveTo(cx - 13, 60)
          ..quadraticBezierTo(cx - 12, 44, cx, 40)
          ..quadraticBezierTo(cx + 12, 44, cx + 13, 60)
          ..close(),
        Paint()..color = _trim,
      );
      canvas.drawLine(
        Offset(cx, 40),
        Offset(cx, 30),
        Paint()
          ..color = StoryInk.ink
          ..strokeWidth = 1.2,
      );
    }
  }

  /// The clock tower, rising out of the middle, its clock at noon.
  static void _clockTower(Canvas canvas) {
    const tower = Rect.fromLTRB(178, 40, 222, 184);
    canvas.drawRect(tower, Paint()..color = _brick);
    canvas.drawRect(
      const Rect.fromLTRB(178, 40, 186, 184),
      Paint()..color = StoryInk.ink.withValues(alpha: 0.08),
    );
    final trim = Paint()..color = _trim;
    canvas.drawRect(const Rect.fromLTRB(174, 36, 226, 41), trim);
    canvas.drawRect(const Rect.fromLTRB(176, 84, 224, 88), trim);
    // The clock, white with a black rim, both hands straight up.
    const face = Offset(200, 62);
    canvas.drawCircle(face, 15, trim);
    canvas.drawCircle(
      face,
      15,
      Paint()
        ..color = StoryInk.ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );
    final tick = Paint()
      ..color = StoryInk.ink
      ..strokeWidth = 1.1;
    for (var i = 0; i < 12; i++) {
      final a = i * math.pi / 6;
      canvas.drawLine(
        face + Offset(math.sin(a), -math.cos(a)) * 11.5,
        face + Offset(math.sin(a), -math.cos(a)) * 13.5,
        tick,
      );
    }
    canvas.drawLine(face, face + const Offset(0, -10), tick..strokeWidth = 1.8);
    canvas.drawLine(
      face,
      face + const Offset(0.6, -7),
      tick..strokeWidth = 2.4,
    );
    canvas.drawCircle(face, 1.6, Paint()..color = StoryInk.ink);
    // The entrance at the tower's foot: a tall arch onto the dark booking
    // hall, a white surround, and the name board over it (blank, as signboard
    // text comes from the telling).
    final mouth = Path()
      ..moveTo(186, 184)
      ..lineTo(186, 166)
      ..arcToPoint(const Offset(214, 166), radius: const Radius.circular(14))
      ..lineTo(214, 184)
      ..close();
    canvas.drawPath(
      mouth,
      Paint()
        ..color = _trim
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );
    canvas.drawPath(mouth, Paint()..color = _arch);
    canvas.drawRRect(
      RRect.fromLTRBR(182, 136, 218, 147, const Radius.circular(1.4)),
      Paint()..color = _trim,
    );
    canvas.drawRect(
      const Rect.fromLTRB(184, 138, 216, 145),
      Paint()..color = StoryInk.leaf.withValues(alpha: 0.85),
    );
    // Arched windows below the clock.
    _archWindow(canvas, 186, 96, 10, 22);
    _archWindow(canvas, 204, 96, 10, 22);
    // The crown: a stepped top and a flag.
    canvas.drawPath(
      Path()
        ..moveTo(176, 36)
        ..lineTo(186, 22)
        ..lineTo(214, 22)
        ..lineTo(224, 36)
        ..close(),
      Paint()..color = _brickShade,
    );
    canvas.drawRect(const Rect.fromLTRB(186, 19, 214, 23), trim);
    canvas.drawLine(
      const Offset(200, 19),
      const Offset(200, 2),
      Paint()
        ..color = StoryInk.ink
        ..strokeWidth = 1,
    );
    canvas.drawPath(
      Path()
        ..moveTo(200, 3)
        ..lineTo(212, 6)
        ..lineTo(200, 9)
        ..close(),
      Paint()..color = StoryInk.marigold,
    );
  }

  /// An arch-topped window with a white surround and a dark pane.
  static void _archWindow(
    Canvas canvas,
    double x,
    double y,
    double w,
    double h,
  ) {
    final pane = Path()
      ..moveTo(x, y + h)
      ..lineTo(x, y + w / 2)
      ..arcToPoint(Offset(x + w, y + w / 2), radius: Radius.circular(w / 2))
      ..lineTo(x + w, y + h)
      ..close();
    canvas.drawPath(
      pane,
      Paint()
        ..color = _trim
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );
    canvas.drawPath(pane, Paint()..color = _arch);
  }

  static void _forecourt(Canvas canvas) {
    // The forecourt, baking: a pale band and a darker road beyond.
    canvas.drawRect(
      const Rect.fromLTRB(0, 184, storyWorldWidth, storyWorldHeight),
      Paint()..color = StoryInk.footpath,
    );
    canvas.drawRect(
      const Rect.fromLTRB(0, 184, storyWorldWidth, 188),
      Paint()..color = StoryInk.ink.withValues(alpha: 0.12),
    );
    // Paving joints.
    final joint = Paint()
      ..color = StoryInk.ink.withValues(alpha: 0.07)
      ..strokeWidth = 1;
    for (var y = 196.0; y < storyWorldHeight; y += 14) {
      canvas.drawLine(Offset(0, y), Offset(storyWorldWidth, y), joint);
    }
    for (var x = 10.0; x < storyWorldWidth; x += 34) {
      canvas.drawLine(Offset(x, 188), Offset(x - 12, storyWorldHeight), joint);
    }
    // Hard noon shadows, short, right under things.
    final shadow = Paint()..color = StoryInk.ink.withValues(alpha: 0.12);
    canvas.drawOval(const Rect.fromLTRB(318, 212, 392, 220), shadow);
  }

  /// Yellow-and-black autos waiting at the kerb, far side of the forecourt.
  static void _autos(Canvas canvas) {
    for (final (x, flip) in [(22.0, 1.0), (52.0, 1.0), (262.0, -1.0)]) {
      canvas.save();
      canvas.translate(x, 186);
      canvas.scale(flip, 1);
      final body = Path()
        ..moveTo(0, 16)
        ..lineTo(0, 6)
        ..quadraticBezierTo(2, 0, 10, 0)
        ..lineTo(22, 0)
        ..lineTo(24, 16)
        ..close();
      canvas.drawPath(body, Paint()..color = StoryInk.marigold);
      // The black canopy that every Chennai auto wears.
      canvas.drawRRect(
        RRect.fromLTRBR(4, -6, 24, 1, const Radius.circular(3)),
        Paint()..color = StoryInk.ink,
      );
      canvas.drawRect(
        const Rect.fromLTRB(5, 2, 13, 9),
        Paint()..color = StoryInk.windshield,
      );
      final tyre = Paint()..color = StoryInk.ink;
      canvas.drawCircle(const Offset(4, 17), 3, tyre);
      canvas.drawCircle(const Offset(20, 17), 3, tyre);
      canvas.restore();
    }
  }

  /// A tender-coconut cart in the shade of its own umbrella.
  static void _coconutCart(Canvas canvas) {
    // The umbrella.
    canvas.drawLine(
      const Offset(356, 214),
      const Offset(356, 160),
      Paint()
        ..color = StoryInk.ink
        ..strokeWidth = 1.4,
    );
    final canopy = Path()
      ..moveTo(326, 168)
      ..quadraticBezierTo(356, 148, 386, 168)
      ..close();
    canvas.drawPath(canopy, Paint()..color = StoryInk.teal);
    canvas.save();
    canvas.clipPath(canopy);
    for (var x = 326.0; x < 386; x += 12) {
      canvas.drawRect(
        Rect.fromLTWH(x, 150, 6, 20),
        Paint()..color = StoryInk.paper.withValues(alpha: 0.5),
      );
    }
    canvas.restore();
    // The cart.
    canvas.drawRect(
      const Rect.fromLTRB(330, 194, 384, 204),
      Paint()..color = StoryInk.brickShade,
    );
    final wheel = Paint()..color = StoryInk.ink;
    canvas.drawCircle(const Offset(340, 210), 5, wheel);
    canvas.drawCircle(const Offset(374, 210), 5, wheel);
    canvas.drawCircle(
      const Offset(340, 210),
      2,
      Paint()..color = StoryInk.marigold,
    );
    canvas.drawCircle(
      const Offset(374, 210),
      2,
      Paint()..color = StoryInk.marigold,
    );
    // A heap of green coconuts.
    final nut = Paint()..color = StoryInk.leaf;
    final nutLight = Paint()
      ..color = Color.lerp(StoryInk.leaf, StoryInk.paper, 0.25)!;
    for (final (x, y) in [
      (336.0, 190.0),
      (346.0, 189.0),
      (356.0, 190.0),
      (366.0, 189.0),
      (376.0, 190.0),
      (341.0, 182.0),
      (351.0, 181.0),
      (361.0, 182.0),
      (371.0, 181.0),
      (356.0, 174.0),
    ]) {
      canvas.drawOval(
        Rect.fromCenter(center: Offset(x, y), width: 10, height: 9),
        nut,
      );
      canvas.drawCircle(Offset(x - 2, y - 2), 1.6, nutLight);
    }
    // One cut open, a straw in it.
    canvas.drawCircle(
      const Offset(366, 176),
      2.4,
      Paint()..color = StoryInk.paper,
    );
    canvas.drawLine(
      const Offset(366, 176),
      const Offset(369, 168),
      Paint()
        ..color = StoryInk.brick
        ..strokeWidth = 1,
    );
  }
}

/// The crowd spilling out of the station: commuters, a porter in red with a
/// trunk on his head, a family with too many bags. They shift and bob when
/// the scene cues them (`crowd bustle`).
class StationCrowd extends StoryActor {
  StationCrowd({required super.actorId})
    : super(linkColor: StoryInk.brick, position: Vector2.zero(), priority: -6);

  double _left = 0;
  double _clock = 0;

  @override
  Offset get glowCentre => const Offset(200, 196);
  @override
  double get glowRadius => 90;
  @override
  Vector2 get bubbleAnchor => Vector2(200, 170);

  @override
  double perform(String anim, double seconds) {
    if (game.reducedMotion) return 0;
    _left = math.max(1.6, seconds);
    return _left;
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (_left > 0) {
      _left -= dt;
      _clock += dt;
    }
  }

  // x, height, shirt, carrying something on the head.
  static final _people = [
    (96.0, 30.0, StoryInk.teal, false),
    (112.0, 27.0, Color.lerp(StoryInk.marigold, StoryInk.paper, 0.3)!, false),
    (150.0, 31.0, StoryInk.brick, true), // the porter
    (166.0, 28.0, StoryInk.leafShade, false),
    (236.0, 29.0, StoryInk.denim, false),
    (252.0, 24.0, StoryInk.marigoldShade, false),
    (268.0, 30.0, Color.lerp(StoryInk.paper, StoryInk.teal, 0.4)!, false),
    (296.0, 28.0, StoryInk.brickShade, false),
  ];

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    for (final (i, (x, h, shirt, load)) in _people.indexed) {
      // Each one moves on their own beat while the crowd is cued.
      final bob = _left > 0 ? math.sin(_clock * 9 + i * 1.7).abs() * 1.6 : 0.0;
      final drift = _left > 0 ? math.sin(_clock * 2.6 + i) * 2.2 : 0.0;
      final base = Offset(x + drift, 206 - bob);
      final skin = i.isEven ? StoryInk.skinDeep : StoryInk.skinWarm;
      // Legs, body, head: small and far, so drawn simply.
      canvas.drawRect(
        Rect.fromLTRB(base.dx - 3, base.dy - h * 0.42, base.dx + 3, base.dy),
        Paint()..color = Color.lerp(StoryInk.ink, StoryInk.paper, 0.3)!,
      );
      canvas.drawRRect(
        RRect.fromLTRBR(
          base.dx - 5,
          base.dy - h * 0.86,
          base.dx + 5,
          base.dy - h * 0.4,
          const Radius.circular(3),
        ),
        Paint()..color = shirt,
      );
      final head = Offset(base.dx, base.dy - h);
      canvas.drawCircle(head, 4, Paint()..color = skin);
      canvas.drawArc(
        Rect.fromCircle(center: head, radius: 4.2),
        math.pi,
        math.pi,
        true,
        Paint()..color = StoryInk.ink,
      );
      if (load) {
        // The porter's trunk, balanced on a coil of cloth.
        canvas.drawRect(
          Rect.fromLTRB(head.dx - 8, head.dy - 12, head.dx + 8, head.dy - 4),
          Paint()..color = StoryInk.leaf,
        );
        canvas.drawRect(
          Rect.fromLTRB(head.dx - 8, head.dy - 9, head.dx + 8, head.dy - 8),
          Paint()..color = StoryInk.marigold,
        );
      }
    }
  }
}

/// Pigeons along the cornice, pecking and shuffling.
class CornicePigeons extends IdleBit {
  CornicePigeons() : super(seconds: 1.6, chance: 0.7, position: Vector2(0, 0));

  static final _grey = Color.lerp(StoryInk.paper, StoryInk.ink, 0.42)!;

  @override
  void render(Canvas canvas) {
    final body = Paint()..color = _grey;
    final neck = Paint()..color = Color.lerp(StoryInk.teal, _grey, 0.4)!;
    for (final (i, x) in [118.0, 132.0, 262.0, 286.0].indexed) {
      // Each in turn dips its head to peck.
      final peck = math.max(0.0, math.sin((t * 2 - i * 0.25) * math.pi)) * 2.4;
      final y = 89.0;
      canvas.drawOval(Rect.fromLTRB(x - 4.6, y - 5, x + 3.4, y), body);
      canvas.drawCircle(Offset(x + 3.6, y - 5.4 + peck), 2.2, neck);
      canvas.drawLine(
        Offset(x + 5.4, y - 5.2 + peck),
        Offset(x + 6.8, y - 4.6 + peck),
        Paint()
          ..color = StoryInk.marigoldShade
          ..strokeWidth = 0.9,
      );
      canvas.drawLine(
        Offset(x - 4.4, y - 3),
        Offset(x - 7.4, y - 1.6),
        Paint()
          ..color = _grey
          ..strokeWidth = 2,
      );
    }
  }
}

/// Heat coming off the forecourt in slow waves.
class HeatShimmer extends IdleBit {
  HeatShimmer() : super(seconds: 2.6, chance: 0.8, position: Vector2(0, 0));

  @override
  void render(Canvas canvas) {
    if (t == 0) return;
    final fade = math.sin(t * math.pi);
    final line = Paint()
      ..color = StoryInk.paper.withValues(alpha: 0.32 * fade)
      ..strokeWidth = 1.1
      ..style = PaintingStyle.stroke;
    for (final (x, y) in [
      (60.0, 196.0),
      (150.0, 190.0),
      (232.0, 198.0),
      (310.0, 192.0),
    ]) {
      final path = Path()..moveTo(x, y);
      for (var i = 1; i <= 6; i++) {
        path.lineTo(x + i * 6, y - 3 * math.sin(i * 1.3 + t * 8) - t * 6);
      }
      canvas.drawPath(path, line);
    }
  }
}
