import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:words625/views/story/scene/engine/idle_bit.dart';
import 'package:words625/views/story/scene/engine/paint_kit.dart';
import 'package:words625/views/story/scene/engine/story_palette.dart';

final _steel = Color.lerp(StoryInk.paper, StoryInk.ink, 0.32)!;
final _brass = Color.lerp(StoryInk.marigold, StoryInk.brick, 0.25)!;
final _banana = Color.lerp(StoryInk.leaf, StoryInk.marigold, 0.15)!;
final _maroon = Color.lerp(StoryInk.brick, StoryInk.ink, 0.45)!;
final _rose = Color.lerp(StoryInk.brick, const Color(0xFFD0406A), 0.55)!;

void _marigoldString(Canvas canvas, Offset a, Offset b, {double sag = 12}) {
  const n = 18;
  for (var i = 0; i <= n; i++) {
    final t = i / n;
    canvas.drawCircle(
      Offset(
        a.dx + (b.dx - a.dx) * t,
        a.dy + (b.dy - a.dy) * t + sag * 4 * t * (1 - t),
      ),
      2.6,
      fillOf(i.isEven ? StoryInk.marigold : StoryInk.marigoldShade),
    );
  }
}

/// `bg.airport_arrivals`: Shamshabad at three in the morning. A glass wall
/// onto the apron and a plane's tail lit up, an arrivals board in rows of
/// amber, a steel barrier with its belt, and the frosted doors everyone is
/// watching.
class AirportArrivalsBackdrop extends PositionComponent {
  AirportArrivalsBackdrop() : super(priority: -10);

  static const double ground = 226;

  late final Picture _picture = recordPicture(_paint);

  @override
  void render(Canvas canvas) => canvas.drawPicture(_picture);

  void _paint(Canvas canvas) {
    // The roof: a long white truss.
    canvas.drawRect(
      const Rect.fromLTWH(0, 0, storyWorldWidth, ground),
      fillOf(Color.lerp(StoryInk.paper, StoryInk.ink, 0.1)!),
    );
    final truss = strokeOf(
      Color.lerp(StoryInk.paper, StoryInk.ink, 0.25)!,
      1.4,
    );
    for (var x = 0.0; x <= storyWorldWidth; x += 40) {
      canvas.drawLine(Offset(x, 0), Offset(x + 20, 22), truss);
      canvas.drawLine(Offset(x + 40, 0), Offset(x + 20, 22), truss);
    }
    canvas.drawLine(const Offset(0, 22), const Offset(400, 22), truss);
    _glass(canvas);
    _board(canvas);
    _doors(canvas);
    // Floor: polished, the lights in it.
    canvas.drawRect(
      const Rect.fromLTRB(0, ground, storyWorldWidth, storyWorldHeight),
      fillOf(Color.lerp(StoryInk.paper, StoryInk.ink, 0.2)!),
    );
    final shine = fillOf(StoryInk.paper.withValues(alpha: 0.35));
    for (var x = 30.0; x < 400; x += 80) {
      canvas.drawOval(
        Rect.fromCenter(center: Offset(x, ground + 14), width: 36, height: 5),
        shine,
      );
    }
    _barrier(canvas);
  }

  void _glass(Canvas canvas) {
    const r = Rect.fromLTRB(0, 30, 150, 170);
    canvas.drawRect(
      r,
      Paint()
        ..shader = Gradient.linear(r.topCenter, r.bottomCenter, [
          storyNightSky,
          Color.lerp(storyNightSky, StoryInk.teal, 0.5)!,
        ]),
    );
    // The apron lights, and a tail fin.
    for (var i = 0; i < 9; i++) {
      canvas.drawCircle(Offset(8.0 + i * 17, 150), 1.4, fillOf(storyLampLight));
    }
    canvas.drawPath(
      Path()
        ..moveTo(70, 146)
        ..lineTo(92, 96)
        ..lineTo(108, 96)
        ..lineTo(104, 146)
        ..close(),
      fillOf(StoryInk.paper),
    );
    canvas.drawRect(
      const Rect.fromLTRB(92, 104, 107, 112),
      fillOf(StoryInk.teal),
    );
    canvas.drawRect(
      const Rect.fromLTRB(20, 140, 150, 148),
      fillOf(StoryInk.paper),
    );
    final mullion = strokeOf(_steel, 3);
    for (var x = 0.0; x <= 150; x += 50) {
      canvas.drawLine(Offset(x, 30), Offset(x, 170), mullion);
    }
    canvas.drawLine(const Offset(0, 100), const Offset(150, 100), mullion);
  }

  /// The arrivals board: rows of amber bars that read as flights without
  /// spelling any.
  void _board(Canvas canvas) {
    const r = Rect.fromLTRB(176, 38, 300, 104);
    canvas.drawRRect(
      RRect.fromRectAndRadius(r, const Radius.circular(3)),
      fillOf(StoryInk.ink),
    );
    final amber = fillOf(storyLampLight.withValues(alpha: 0.9));
    final green = fillOf(Color.lerp(StoryInk.leaf, StoryInk.paper, 0.35)!);
    for (var row = 0; row < 6; row++) {
      final y = r.top + 8 + row * 9.5;
      canvas.drawRect(Rect.fromLTWH(r.left + 6, y, 22, 4), amber);
      canvas.drawRect(Rect.fromLTWH(r.left + 34, y, 46, 4), amber);
      canvas.drawRect(
        Rect.fromLTWH(r.left + 88, y, 28, 4),
        row == 2 ? green : amber,
      );
    }
  }

  void _doors(Canvas canvas) {
    const frame = Rect.fromLTRB(310, 56, 400, ground);
    canvas.drawRect(frame, fillOf(_steel));
    canvas.drawRect(
      const Rect.fromLTRB(316, 64, 356, ground),
      fillOf(
        Color.lerp(StoryInk.paper, StoryInk.teal, 0.2)!.withValues(alpha: 0.95),
      ),
    );
    canvas.drawRect(
      const Rect.fromLTRB(360, 64, 400, ground),
      fillOf(
        Color.lerp(StoryInk.paper, StoryInk.teal, 0.2)!.withValues(alpha: 0.95),
      ),
    );
    canvas.drawRect(
      const Rect.fromLTRB(316, 120, 400, 128),
      fillOf(StoryInk.paper.withValues(alpha: 0.5)),
    );
    // The green exit arrow over the doors.
    canvas.drawRect(
      const Rect.fromLTRB(334, 42, 378, 52),
      fillOf(StoryInk.leafShade),
    );
    canvas.drawPath(
      Path()
        ..moveTo(350, 47)
        ..lineTo(362, 47)
        ..moveTo(358, 44)
        ..lineTo(362, 47)
        ..lineTo(358, 50),
      strokeOf(StoryInk.paper, 1.4)..style = PaintingStyle.stroke,
    );
    // The people waiting, a row of shadows with placards.
    final crowd = fillOf(Color.lerp(StoryInk.paper, StoryInk.ink, 0.38)!);
    for (var i = 0; i < 9; i++) {
      final x = 158.0 + i * 17;
      canvas.drawCircle(Offset(x, 150 - (i % 3) * 3), 6, crowd);
      canvas.drawRRect(
        RRect.fromLTRBR(
          x - 7,
          156 - (i % 3) * 3,
          x + 7,
          196,
          const Radius.circular(5),
        ),
        crowd,
      );
      if (i % 3 == 1) {
        canvas.drawRect(
          Rect.fromLTWH(x - 9, 140, 18, 11),
          fillOf(StoryInk.paper),
        );
      }
    }
  }

  void _barrier(Canvas canvas) {
    for (var x = 150.0; x <= 300; x += 50) {
      canvas.drawRect(Rect.fromLTRB(x - 2, 186, x + 2, ground), fillOf(_steel));
      canvas.drawOval(
        Rect.fromCenter(center: Offset(x, ground), width: 14, height: 4),
        fillOf(_steel),
      );
    }
    canvas.drawRect(
      const Rect.fromLTRB(150, 188, 300, 192),
      fillOf(StoryInk.teal),
    );
  }
}

/// `bg.jammi_tree`: Dasara evening at a neighbourhood temple. A white
/// gopuram, the big jammi tree everyone strips for its leaves, rangoli at
/// the gate, and a sky going orange.
class JammiTreeBackdrop extends PositionComponent {
  JammiTreeBackdrop() : super(priority: -10);

  static const double ground = 224;

  late final Picture _picture = recordPicture(_paint);

  @override
  void render(Canvas canvas) => canvas.drawPicture(_picture);

  void _paint(Canvas canvas) {
    canvas.drawRect(
      const Rect.fromLTWH(0, 0, storyWorldWidth, ground),
      Paint()
        ..shader = Gradient.linear(Offset.zero, const Offset(0, 160), [
          Color.lerp(StoryInk.skyline, storyDawnPink, 0.3)!,
          storyDawnGold,
        ]),
    );
    _temple(canvas);
    // The compound wall, striped red and white as temple walls are.
    for (var x = 0.0; x < storyWorldWidth; x += 20) {
      canvas.drawRect(
        Rect.fromLTRB(x, 160, x + 20, 196),
        fillOf((x ~/ 20).isEven ? StoryInk.brick : StoryInk.paper),
      );
    }
    canvas.drawRect(
      const Rect.fromLTRB(0, 156, storyWorldWidth, 161),
      fillOf(Color.lerp(StoryInk.paper, StoryInk.ink, 0.2)!),
    );
    _tree(canvas);
    canvas.drawRect(
      const Rect.fromLTRB(0, 196, storyWorldWidth, storyWorldHeight),
      fillOf(Color.lerp(StoryInk.khaki, StoryInk.paper, 0.2)!),
    );
    // A muggu at the gate: dots and loops in white.
    final chalk = strokeOf(StoryInk.paper, 1.2)..style = PaintingStyle.stroke;
    for (var i = 0; i < 4; i++) {
      canvas.drawCircle(Offset(200, ground + 12), 6.0 + i * 5, chalk);
    }
    for (var i = 0; i < 8; i++) {
      final a = i * math.pi / 4;
      canvas.drawCircle(
        Offset(200 + math.cos(a) * 26, ground + 12 + math.sin(a) * 10),
        2,
        fillOf(StoryInk.brick),
      );
    }
    // Leaves underfoot where people have been plucking.
    final leaf = fillOf(Color.lerp(StoryInk.leaf, StoryInk.khaki, 0.3)!);
    for (var i = 0; i < 40; i++) {
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset((i * 43 % 380) + 10.0, ground + 4 + (i * 7 % 28)),
          width: 3,
          height: 1.6,
        ),
        leaf,
      );
    }
  }

  void _temple(Canvas canvas) {
    final white = Color.lerp(StoryInk.paper, StoryInk.marigold, 0.06)!;
    // A stepped gopuram, tier on tier.
    for (var i = 0; i < 5; i++) {
      final half = 40.0 - i * 7;
      final top = 150.0 - (i + 1) * 20;
      canvas.drawRect(
        Rect.fromLTRB(300 - half, top, 300 + half, top + 20),
        fillOf(white),
      );
      canvas.drawRect(
        Rect.fromLTRB(300 - half, top + 16, 300 + half, top + 20),
        fillOf(Color.lerp(white, StoryInk.ink, 0.12)!),
      );
      for (var x = 300 - half + 6; x < 300 + half - 4; x += 10) {
        canvas.drawRect(
          Rect.fromLTWH(x, top + 6, 4, 8),
          fillOf(Color.lerp(white, StoryInk.brick, 0.35)!),
        );
      }
    }
    canvas.drawPath(
      Path()
        ..moveTo(286, 50)
        ..quadraticBezierTo(300, 34, 314, 50)
        ..close(),
      fillOf(white),
    );
    canvas.drawLine(
      const Offset(300, 40),
      const Offset(300, 28),
      strokeOf(StoryInk.marigold, 2),
    );
    canvas.drawCircle(const Offset(300, 27), 2.4, fillOf(StoryInk.marigold));
    // The saffron flag.
    canvas.drawLine(
      const Offset(338, 60),
      const Offset(338, 150),
      strokeOf(_steel, 1.4),
    );
    canvas.drawPath(
      Path()
        ..moveTo(338, 60)
        ..lineTo(358, 66)
        ..lineTo(338, 72)
        ..close(),
      fillOf(StoryInk.marigold),
    );
  }

  /// The jammi: a gnarled trunk and a cloud of tiny feathery leaves.
  void _tree(Canvas canvas) {
    final bark = Color.lerp(StoryInk.brickShade, StoryInk.ink, 0.4)!;
    canvas.drawPath(
      Path()
        ..moveTo(96, 200)
        ..quadraticBezierTo(104, 150, 92, 110)
        ..lineTo(104, 110)
        ..quadraticBezierTo(116, 150, 112, 200)
        ..close(),
      fillOf(bark),
    );
    canvas.drawLine(
      const Offset(100, 130),
      const Offset(70, 100),
      strokeOf(bark, 5),
    );
    canvas.drawLine(
      const Offset(104, 124),
      const Offset(140, 96),
      strokeOf(bark, 5),
    );
    final greens = [
      StoryInk.leafShade,
      StoryInk.leaf,
      Color.lerp(StoryInk.leaf, StoryInk.marigold, 0.15)!,
    ];
    final rnd = math.Random(9);
    for (var i = 0; i < 420; i++) {
      final a = rnd.nextDouble() * math.pi * 2;
      final d = math.sqrt(rnd.nextDouble());
      final p = Offset(102 + math.cos(a) * d * 72, 82 + math.sin(a) * d * 40);
      canvas.drawCircle(p, 2.2, fillOf(greens[i % 3]));
    }
    // A red thread tied round the trunk, for the puja.
    canvas.drawLine(
      const Offset(95, 168),
      const Offset(113, 166),
      strokeOf(StoryInk.brick, 2),
    );
    canvas.drawCircle(const Offset(104, 184), 4, fillOf(StoryInk.marigold));
  }
}

/// A palapitta, the Indian roller: crosses the sky in a flash of blue. On
/// Dasara, seeing one is the year's luck.
class Palapitta extends IdleBit {
  Palapitta()
    : super(seconds: 2.6, chance: 0.7, position: Vector2(0, 0), priority: -6);

  @override
  void render(Canvas canvas) {
    if (t <= 0) return;
    final x = -20 + t * 440;
    final y = 70 - math.sin(t * math.pi) * 40;
    final flap = math.sin(t * math.pi * 14);
    final blue = Color.lerp(StoryInk.teal, const Color(0xFF3A7BD5), 0.6)!;
    canvas.save();
    canvas.translate(x, y);
    canvas.drawOval(
      const Rect.fromLTRB(-7, -3, 7, 3),
      fillOf(Color.lerp(blue, StoryInk.brick, 0.35)!),
    );
    canvas.drawPath(
      Path()
        ..moveTo(-2, 0)
        ..lineTo(-8, -10 * flap)
        ..lineTo(5, -1)
        ..close(),
      fillOf(blue),
    );
    canvas.drawCircle(
      const Offset(7, -1),
      2.6,
      fillOf(Color.lerp(blue, StoryInk.paper, 0.3)!),
    );
    canvas.restore();
  }
}

/// `bg.dasara_stage`: the colony's Dasara stage. A maroon curtain, a
/// marigold toran, banana stems tied at either side, a tall brass lamp,
/// strings of bulbs, and on the boards a brass plate for the tarangam.
class DasaraStageBackdrop extends PositionComponent {
  DasaraStageBackdrop() : super(priority: -10);

  static const double ground = 222;

  late final Picture _picture = recordPicture(_paint);

  @override
  void render(Canvas canvas) => canvas.drawPicture(_picture);

  void _paint(Canvas canvas) {
    canvas.drawRect(
      const Rect.fromLTWH(0, 0, storyWorldWidth, ground),
      fillOf(_maroon),
    );
    // Curtain folds.
    for (var x = 0.0; x < storyWorldWidth; x += 22) {
      canvas.drawRect(
        Rect.fromLTRB(x, 0, x + 8, ground),
        fillOf(Color.lerp(_maroon, StoryInk.ink, 0.2)!),
      );
    }
    canvas.drawCircle(
      const Offset(220, 110),
      150,
      Paint()
        ..shader = Gradient.radial(const Offset(220, 110), 150, [
          storyLampLight.withValues(alpha: 0.35),
          storyLampLight.withValues(alpha: 0),
        ]),
    );
    // Valance and toran.
    canvas.drawRect(
      const Rect.fromLTRB(0, 0, storyWorldWidth, 22),
      fillOf(Color.lerp(_maroon, StoryInk.marigold, 0.3)!),
    );
    for (var x = 10.0; x < 400; x += 20) {
      canvas.drawPath(
        Path()
          ..moveTo(x - 6, 22)
          ..lineTo(x, 34)
          ..lineTo(x + 6, 22)
          ..close(),
        fillOf(StoryInk.leaf),
      );
    }
    for (var i = 0; i < 4; i++) {
      _marigoldString(
        canvas,
        Offset(i * 100.0, 24),
        Offset(i * 100.0 + 100, 24),
        sag: 14,
      );
    }
    // A painted backdrop panel: Durga's lion as a gold silhouette circle.
    canvas.drawCircle(
      const Offset(220, 92),
      34,
      fillOf(Color.lerp(_maroon, StoryInk.marigold, 0.45)!),
    );
    canvas.drawCircle(const Offset(220, 92), 26, fillOf(_maroon));
    for (var i = 0; i < 16; i++) {
      final a = i * math.pi / 8;
      canvas.drawLine(
        Offset(220 + math.cos(a) * 28, 92 + math.sin(a) * 28),
        Offset(220 + math.cos(a) * 34, 92 + math.sin(a) * 34),
        strokeOf(StoryInk.marigold, 2),
      );
    }
    canvas.drawCircle(const Offset(220, 92), 6, fillOf(StoryInk.marigold));
    _bananaStem(canvas, 14);
    _bananaStem(canvas, 386);
    _lamp(canvas, 46);
    // Bulb strings down each side.
    for (final x in [30.0, 370.0]) {
      for (var y = 40.0; y < 200; y += 10) {
        canvas.drawCircle(Offset(x, y), 1.6, fillOf(storyLampLight));
      }
    }
    // The boards.
    canvas.drawRect(
      const Rect.fromLTRB(0, ground, storyWorldWidth, storyWorldHeight),
      fillOf(Color.lerp(StoryInk.brickShade, StoryInk.khaki, 0.45)!),
    );
    final seam = strokeOf(
      Color.lerp(StoryInk.brickShade, StoryInk.ink, 0.2)!,
      1,
    );
    for (var y = ground + 8; y < storyWorldHeight; y += 9) {
      canvas.drawLine(Offset(0, y), Offset(storyWorldWidth, y), seam);
    }
    // The tarangam plate under the dancer's feet, at the middle of the stage.
    canvas.drawOval(
      const Rect.fromLTRB(206, ground - 3, 242, ground + 5),
      fillOf(Color.lerp(_brass, StoryInk.ink, 0.2)!),
    );
    canvas.drawOval(
      const Rect.fromLTRB(208, ground - 4, 240, ground + 3),
      fillOf(_brass),
    );
    // Footlights.
    for (var x = 20.0; x < 400; x += 40) {
      canvas.drawRect(
        Rect.fromLTRB(x, storyWorldHeight - 8, x + 14, storyWorldHeight),
        fillOf(StoryInk.ink),
      );
      canvas.drawRect(
        Rect.fromLTRB(
          x + 2,
          storyWorldHeight - 8,
          x + 12,
          storyWorldHeight - 6,
        ),
        fillOf(storyLampLight),
      );
    }
  }

  void _bananaStem(Canvas canvas, double x) {
    canvas.drawRect(Rect.fromLTRB(x - 5, 60, x + 5, ground), fillOf(_banana));
    for (var i = 0; i < 4; i++) {
      final side = i.isEven ? 1.0 : -1.0;
      canvas.drawPath(
        Path()
          ..moveTo(x, 70.0 + i * 14)
          ..quadraticBezierTo(
            x + side * 30,
            40.0 + i * 14,
            x + side * 34,
            66.0 + i * 14,
          )
          ..quadraticBezierTo(x + side * 16, 70.0 + i * 14, x, 78.0 + i * 14)
          ..close(),
        fillOf(i.isEven ? StoryInk.leaf : StoryInk.leafShade),
      );
    }
  }

  void _lamp(Canvas canvas, double x) {
    canvas.drawRect(
      Rect.fromLTRB(x - 2, 150, x + 2, ground - 6),
      fillOf(_brass),
    );
    canvas.drawOval(
      Rect.fromLTRB(x - 12, ground - 8, x + 12, ground),
      fillOf(_brass),
    );
    canvas.drawOval(Rect.fromLTRB(x - 10, 146, x + 10, 154), fillOf(_brass));
    for (final dx in [-7.0, 0.0, 7.0]) {
      canvas.drawCircle(
        Offset(x + dx, 140),
        8,
        Paint()
          ..shader = Gradient.radial(Offset(x + dx, 140), 8, [
            storyLampLight.withValues(alpha: 0.7),
            storyLampLight.withValues(alpha: 0),
          ]),
      );
      canvas.drawPath(
        Path()
          ..moveTo(x + dx - 1.6, 146)
          ..quadraticBezierTo(x + dx, 137, x + dx + 1.6, 146)
          ..close(),
        fillOf(storyFlameCore),
      );
    }
  }
}

/// `bg.muggu_lane`: Sankranti dawn in Padma's lane. Every doorstep has a
/// muggu in chalk and colour, gobbemmalu (cow-dung cones crowned with
/// flowers) sit in the middle of each, and a Gangireddu bull in its
/// patchwork coat and bells waits at the far end.
class MugguLaneBackdrop extends PositionComponent {
  MugguLaneBackdrop() : super(priority: -10);

  static const double ground = 222;

  late final Picture _picture = recordPicture(_paint);

  @override
  void render(Canvas canvas) => canvas.drawPicture(_picture);

  void _paint(Canvas canvas) {
    canvas.drawRect(
      const Rect.fromLTWH(0, 0, storyWorldWidth, 170),
      Paint()
        ..shader = Gradient.linear(Offset.zero, const Offset(0, 170), [
          Color.lerp(StoryInk.skyline, storyDawnPink, 0.4)!,
          storyDawnGold,
        ]),
    );
    // Houses along the lane, each a different wash, doors open.
    final washes = [
      Color.lerp(StoryInk.paper, StoryInk.marigold, 0.35)!,
      Color.lerp(StoryInk.paper, StoryInk.teal, 0.3)!,
      Color.lerp(StoryInk.paper, _rose, 0.25)!,
      Color.lerp(StoryInk.paper, StoryInk.leaf, 0.3)!,
    ];
    for (var i = 0; i < 5; i++) {
      final x = i * 84.0 - 6;
      final top = 70.0 + (i * 19 % 30);
      canvas.drawRect(
        Rect.fromLTRB(x, top, x + 84, 182),
        fillOf(washes[i % 4]),
      );
      canvas.drawRect(
        Rect.fromLTRB(x, top - 5, x + 84, top),
        fillOf(Color.lerp(washes[i % 4], StoryInk.ink, 0.2)!),
      );
      canvas.drawRect(
        Rect.fromLTRB(x + 30, 130, x + 54, 182),
        fillOf(StoryInk.interior),
      );
      canvas.drawRect(
        Rect.fromLTRB(x + 8, 112, x + 22, 130),
        fillOf(StoryInk.interior.withValues(alpha: 0.7)),
      );
      _marigoldString(canvas, Offset(x + 28, 128), Offset(x + 56, 128), sag: 6);
      // Mango leaves over the door.
      for (var l = 0; l < 6; l++) {
        canvas.drawPath(
          Path()
            ..moveTo(x + 31 + l * 4.4, 126)
            ..lineTo(x + 33 + l * 4.4, 134)
            ..lineTo(x + 35 + l * 4.4, 126)
            ..close(),
          fillOf(StoryInk.leaf),
        );
      }
    }
    _bull(canvas, 344, 182);
    // The lane: swept and washed with cow-dung water, darker.
    canvas.drawRect(
      const Rect.fromLTRB(0, 182, storyWorldWidth, storyWorldHeight),
      fillOf(Color.lerp(StoryInk.khaki, StoryInk.leafShade, 0.25)!),
    );
    for (var i = 0; i < 4; i++) {
      _muggu(canvas, Offset(56.0 + i * 96, 238), i);
    }
  }

  /// A muggu: a grid of dots, loops round them, petals of colour, and a
  /// gobbemma in the middle with a marigold on top.
  void _muggu(Canvas canvas, Offset c, int seed) {
    final colours = [StoryInk.brick, StoryInk.marigold, StoryInk.teal, _rose];
    final chalk = strokeOf(StoryInk.paper, 1.3)..style = PaintingStyle.stroke;
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.scale(1, 0.4);
    for (var i = 0; i < 8; i++) {
      final a = i * math.pi / 4;
      canvas.drawCircle(
        Offset(math.cos(a) * 22, math.sin(a) * 22),
        9,
        fillOf(colours[(i + seed) % 4]),
      );
    }
    canvas.drawCircle(Offset.zero, 32, chalk);
    canvas.drawCircle(Offset.zero, 14, fillOf(StoryInk.paper));
    for (var gx = -2; gx <= 2; gx++) {
      for (var gy = -2; gy <= 2; gy++) {
        canvas.drawCircle(
          Offset(gx * 13.0, gy * 13.0),
          1.2,
          fillOf(StoryInk.paper),
        );
      }
    }
    canvas.restore();
    // The gobbemma, standing up out of it.
    canvas.drawPath(
      Path()
        ..moveTo(c.dx - 5, c.dy)
        ..quadraticBezierTo(c.dx, c.dy - 14, c.dx + 5, c.dy)
        ..close(),
      fillOf(Color.lerp(StoryInk.leafShade, StoryInk.khaki, 0.3)!),
    );
    canvas.drawCircle(Offset(c.dx, c.dy - 10), 3, fillOf(StoryInk.marigold));
  }

  /// The Gangireddu: a bull in a patchwork coat, painted horns, bells.
  void _bull(Canvas canvas, double x, double feet) {
    final hide = Color.lerp(StoryInk.paper, StoryInk.khaki, 0.4)!;
    canvas.drawRRect(
      RRect.fromLTRBR(
        x - 30,
        feet - 44,
        x + 26,
        feet - 16,
        const Radius.circular(12),
      ),
      fillOf(hide),
    );
    for (final dx in [-24.0, -12.0, 12.0, 20.0]) {
      canvas.drawRect(
        Rect.fromLTRB(x + dx - 2.5, feet - 20, x + dx + 2.5, feet),
        fillOf(hide),
      );
    }
    // The coat: squares of colour edged with a gold border.
    final coat = [
      StoryInk.brick,
      StoryInk.teal,
      StoryInk.marigold,
      _rose,
      StoryInk.leaf,
    ];
    for (var i = 0; i < 5; i++) {
      canvas.drawRect(
        Rect.fromLTWH(x - 24 + i * 9.0, feet - 44, 9, 20),
        fillOf(coat[i]),
      );
    }
    canvas.drawRect(
      Rect.fromLTRB(x - 24, feet - 26, x + 21, feet - 23),
      fillOf(_brass),
    );
    // Head, horns painted in stripes, bells round the neck.
    canvas.drawOval(
      Rect.fromLTRB(x + 18, feet - 54, x + 38, feet - 34),
      fillOf(hide),
    );
    for (final side in [-1.0, 1.0]) {
      canvas.drawLine(
        Offset(x + 28 + side * 5, feet - 52),
        Offset(x + 28 + side * 11, feet - 68),
        strokeOf(StoryInk.brick, 3),
      );
      canvas.drawCircle(
        Offset(x + 28 + side * 11, feet - 69),
        2,
        fillOf(StoryInk.marigold),
      );
    }
    for (var i = 0; i < 4; i++) {
      canvas.drawCircle(Offset(x + 20 + i * 4, feet - 33), 1.8, fillOf(_brass));
    }
    canvas.drawCircle(Offset(x + 32, feet - 46), 1.2, fillOf(StoryInk.ink));
  }
}

/// Kites over Hyderabad on Sankranti: a sky full of them, tugging on their
/// lines from roofs we cannot see.
class SankrantiKites extends IdleBit {
  SankrantiKites()
    : super(seconds: 3, chance: 0.9, position: Vector2.zero(), priority: -8);

  static const _kites = [
    (60.0, 34.0, 0),
    (130.0, 60.0, 1),
    (205.0, 26.0, 2),
    (262.0, 70.0, 3),
    (318.0, 40.0, 0),
    (372.0, 64.0, 2),
    (30.0, 84.0, 3),
    (170.0, 92.0, 1),
  ];

  @override
  void render(Canvas canvas) {
    final colours = [StoryInk.brick, StoryInk.marigold, StoryInk.teal, _rose];
    for (final (i, (x, y, c)) in _kites.indexed) {
      final sway = math.sin(t * math.pi * 2 + i) * 3;
      final p = Offset(x + sway, y + math.cos(t * math.pi * 2 + i) * 1.5);
      canvas.drawLine(
        p,
        Offset(x + 30 - i * 6.0, 170),
        strokeOf(StoryInk.ink.withValues(alpha: 0.25), 0.6),
      );
      canvas.save();
      canvas.translate(p.dx, p.dy);
      canvas.rotate(0.2 * math.sin(t * math.pi * 2 + i));
      canvas.drawPath(
        Path()
          ..moveTo(0, -8)
          ..lineTo(7, 0)
          ..lineTo(0, 9)
          ..lineTo(-7, 0)
          ..close(),
        fillOf(colours[c]),
      );
      canvas.drawLine(
        const Offset(0, -8),
        const Offset(0, 9),
        strokeOf(StoryInk.paper.withValues(alpha: 0.6), 0.8),
      );
      canvas.drawLine(
        const Offset(0, 9),
        Offset(-2 + sway, 16),
        strokeOf(colours[(c + 1) % 4], 1.2),
      );
      canvas.restore();
    }
  }
}

/// A Lohri bonfire on the terrace: logs, a flame that leaps, sparks going up.
/// [x] and [feet] place its base.
class LohriBonfire extends IdleBit {
  LohriBonfire({double x = 200, double feet = 226})
    : super(seconds: 2, chance: 1, position: Vector2(x, feet), priority: -4);

  @override
  void render(Canvas canvas) {
    final leap = math.sin(t * math.pi * 4) * 3;
    canvas.drawCircle(
      const Offset(0, -18),
      58,
      Paint()
        ..shader = Gradient.radial(const Offset(0, -18), 58, [
          storyLampLight.withValues(alpha: 0.45),
          storyLampLight.withValues(alpha: 0),
        ]),
    );
    final log = strokeOf(
      Color.lerp(StoryInk.brickShade, StoryInk.ink, 0.45)!,
      5,
    );
    canvas.drawLine(const Offset(-18, -2), const Offset(16, -10), log);
    canvas.drawLine(const Offset(18, -2), const Offset(-14, -10), log);
    canvas.drawPath(
      Path()
        ..moveTo(-16, -6)
        ..quadraticBezierTo(-14, -26 - leap, -4, -30)
        ..quadraticBezierTo(0, -44 - leap, 4, -30)
        ..quadraticBezierTo(14, -26 + leap, 16, -6)
        ..close(),
      fillOf(StoryInk.brick),
    );
    canvas.drawPath(
      Path()
        ..moveTo(-10, -6)
        ..quadraticBezierTo(-6, -22 + leap, 0, -32 - leap)
        ..quadraticBezierTo(6, -22, 10, -6)
        ..close(),
      fillOf(StoryInk.marigold),
    );
    canvas.drawPath(
      Path()
        ..moveTo(-4, -6)
        ..quadraticBezierTo(0, -20 - leap, 4, -6)
        ..close(),
      fillOf(storyFlameCore),
    );
    for (var i = 0; i < 5; i++) {
      final rise = (t + i / 5) % 1;
      canvas.drawCircle(
        Offset(math.sin(i * 2.3 + rise * 6) * 10, -34 - rise * 40),
        1.2,
        fillOf(storyLampLight.withValues(alpha: 1 - rise)),
      );
    }
  }
}
