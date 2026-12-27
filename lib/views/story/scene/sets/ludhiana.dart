import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:words625/views/story/scene/engine/idle_bit.dart';
import 'package:words625/views/story/scene/engine/paint_kit.dart';
import 'package:words625/views/story/scene/engine/story_palette.dart';

final _whitewash = Color.lerp(StoryInk.paper, StoryInk.marigold, 0.08)!;
final _brickWall = Color.lerp(StoryInk.brick, StoryInk.paper, 0.3)!;
final _mustard = Color.lerp(StoryInk.marigold, StoryInk.leaf, 0.18)!;
final _rope = Color.lerp(StoryInk.khaki, StoryInk.paper, 0.25)!;
final _woodDark = Color.lerp(StoryInk.brickShade, StoryInk.ink, 0.35)!;
final _brass = Color.lerp(StoryInk.marigold, StoryInk.brick, 0.25)!;
final _rose = Color.lerp(StoryInk.brick, const Color(0xFFD0406A), 0.55)!;
final _tuberose = Color.lerp(StoryInk.paper, StoryInk.leaf, 0.05)!;
final _purple = Color.lerp(StoryInk.teal, const Color(0xFF8E4FA0), 0.7)!;

/// A Bathukamma: concentric rings of flowers stacked into a tower on a
/// brass plate, the turmeric Gauramma on top. [scale] 1 is about 38 tall.
void drawBathukamma(Canvas canvas, Offset base, {double scale = 1}) {
  canvas.save();
  canvas.translate(base.dx, base.dy);
  canvas.scale(scale);
  canvas.drawOval(
    const Rect.fromLTRB(-22, -4, 22, 4),
    fillOf(Color.lerp(_brass, StoryInk.ink, 0.15)!),
  );
  canvas.drawOval(const Rect.fromLTRB(-20, -5, 20, 2), fillOf(_brass));
  final tiers = [
    StoryInk.marigold,
    _rose,
    _tuberose,
    StoryInk.marigoldShade,
    _purple,
    StoryInk.marigold,
    _rose,
  ];
  for (var i = 0; i < tiers.length; i++) {
    final half = 18.0 - i * 2.3;
    final top = -4.0 - (i + 1) * 4.4;
    canvas.drawRRect(
      RRect.fromLTRBR(-half, top, half, top + 5, const Radius.circular(2.5)),
      fillOf(tiers[i]),
    );
    final dots = fillOf(Color.lerp(tiers[i], StoryInk.paper, 0.4)!);
    for (var x = -half + 2; x < half - 1; x += 3.4) {
      canvas.drawCircle(Offset(x, top + 2.4), 0.9, dots);
    }
  }
  // Gauramma: a little cone of turmeric with a dot of kumkum.
  canvas.drawPath(
    Path()
      ..moveTo(-3.5, -34.5)
      ..lineTo(0, -42)
      ..lineTo(3.5, -34.5)
      ..close(),
    fillOf(Color.lerp(StoryInk.marigold, StoryInk.paper, 0.1)!),
  );
  canvas.drawCircle(const Offset(0, -37), 0.9, fillOf(StoryInk.brick));
  canvas.restore();
}

/// A string of marigolds, swinging low between two points.
void _garland(Canvas canvas, Offset a, Offset b, {double sag = 14}) {
  const n = 16;
  for (var i = 0; i <= n; i++) {
    final t = i / n;
    final p = Offset(
      a.dx + (b.dx - a.dx) * t,
      a.dy + (b.dy - a.dy) * t + sag * 4 * t * (1 - t),
    );
    canvas.drawCircle(
      p,
      2.6,
      fillOf(i.isEven ? StoryInk.marigold : StoryInk.marigoldShade),
    );
  }
}

/// `bg.ludhiana_hospital`: a ward room in Ludhiana. Pale green walls, a
/// window onto a winter-bright sky and a gurdwara dome, Biji's bed with its
/// rails, a drip stand, a monitor with a calm green line, a steel bedside
/// locker with a steel glass on it, and marigolds somebody brought.
class LudhianaHospitalBackdrop extends PositionComponent {
  LudhianaHospitalBackdrop() : super(priority: -10);

  static const double ground = 226;

  late final Picture _picture = recordPicture(_paint);

  @override
  void render(Canvas canvas) => canvas.drawPicture(_picture);

  static final _wall = Color.lerp(StoryInk.paper, StoryInk.leaf, 0.2)!;
  static final _steel = Color.lerp(StoryInk.paper, StoryInk.ink, 0.3)!;

  void _paint(Canvas canvas) {
    canvas.drawRect(
      const Rect.fromLTWH(0, 0, storyWorldWidth, ground),
      fillOf(_wall),
    );
    canvas.drawRect(
      const Rect.fromLTRB(0, 168, storyWorldWidth, ground),
      fillOf(Color.lerp(_wall, StoryInk.teal, 0.25)!),
    );
    canvas.drawRect(
      const Rect.fromLTRB(0, 166, storyWorldWidth, 169),
      fillOf(Color.lerp(_wall, StoryInk.ink, 0.25)!),
    );
    _window(canvas);
    _curtain(canvas);
    _monitor(canvas);
    _bed(canvas);
    _locker(canvas);
    // Floor: speckled terrazzo.
    canvas.drawRect(
      const Rect.fromLTRB(0, ground, storyWorldWidth, storyWorldHeight),
      fillOf(Color.lerp(StoryInk.paper, StoryInk.ink, 0.14)!),
    );
    final speck = fillOf(Color.lerp(StoryInk.paper, StoryInk.ink, 0.3)!);
    for (var i = 0; i < 90; i++) {
      canvas.drawCircle(
        Offset((i * 37 % 400).toDouble(), ground + 3 + (i * 13 % 32)),
        0.8,
        speck,
      );
    }
  }

  void _window(Canvas canvas) {
    const r = Rect.fromLTRB(150, 34, 262, 124);
    canvas.drawRect(
      r.inflate(5),
      fillOf(Color.lerp(_wall, StoryInk.ink, 0.2)!),
    );
    canvas.drawRect(
      r,
      Paint()
        ..shader = Gradient.linear(r.topCenter, r.bottomCenter, [
          StoryInk.skylineWindow,
          Color.lerp(StoryInk.paper, StoryInk.teal, 0.25)!,
        ]),
    );
    canvas.save();
    canvas.clipRect(r);
    // Roofs, and a gurdwara's white dome with its gold kalash.
    final roofs = fillOf(Color.lerp(StoryInk.skyline, StoryInk.ink, 0.2)!);
    canvas.drawRect(const Rect.fromLTRB(150, 98, 262, 124), roofs);
    canvas.drawRect(const Rect.fromLTRB(160, 90, 184, 124), roofs);
    canvas.drawRect(const Rect.fromLTRB(232, 86, 262, 124), roofs);
    final dome = fillOf(StoryInk.paper);
    canvas.drawRect(const Rect.fromLTRB(194, 84, 222, 110), dome);
    canvas.drawPath(
      Path()
        ..moveTo(192, 86)
        ..quadraticBezierTo(192, 64, 208, 58)
        ..quadraticBezierTo(224, 64, 224, 86)
        ..close(),
      dome,
    );
    canvas.drawLine(
      const Offset(208, 58),
      const Offset(208, 48),
      strokeOf(StoryInk.marigold, 2),
    );
    canvas.drawCircle(const Offset(208, 47), 2.2, fillOf(StoryInk.marigold));
    canvas.restore();
    final bar = strokeOf(Color.lerp(_wall, StoryInk.ink, 0.35)!, 2);
    canvas.drawLine(r.topCenter, r.bottomCenter, bar);
    canvas.drawLine(r.centerLeft, r.centerRight, bar);
  }

  void _curtain(Canvas canvas) {
    canvas.drawLine(
      const Offset(270, 22),
      const Offset(400, 22),
      strokeOf(_steel, 2.5),
    );
    final cloth = Color.lerp(StoryInk.teal, StoryInk.paper, 0.45)!;
    for (var i = 0; i < 6; i++) {
      final x = 340.0 + i * 11;
      canvas.drawRect(
        Rect.fromLTRB(x, 23, x + 11, 160),
        fillOf(i.isEven ? cloth : Color.lerp(cloth, StoryInk.ink, 0.12)!),
      );
    }
  }

  void _monitor(Canvas canvas) {
    canvas.drawLine(
      const Offset(300, 78),
      const Offset(300, 130),
      strokeOf(_steel, 2),
    );
    const box = Rect.fromLTRB(278, 50, 322, 82);
    canvas.drawRRect(
      RRect.fromRectAndRadius(box, const Radius.circular(3)),
      fillOf(StoryInk.ink),
    );
    final line = Path()..moveTo(282, 68);
    for (final (dx, dy) in [
      (6.0, 0.0),
      (2.0, -9.0),
      (2.0, 14.0),
      (2.0, -5.0),
      (8.0, 0.0),
      (2.0, -9.0),
      (2.0, 14.0),
      (2.0, -5.0),
      (10.0, 0.0),
    ]) {
      line.relativeLineTo(dx, dy);
    }
    canvas.drawPath(
      line,
      strokeOf(Color.lerp(StoryInk.leaf, StoryInk.paper, 0.4)!, 1.3)
        ..style = PaintingStyle.stroke,
    );
    // The drip stand, its bag half full.
    canvas.drawLine(
      const Offset(118, 40),
      const Offset(118, ground),
      strokeOf(_steel, 2),
    );
    canvas.drawLine(
      const Offset(108, 40),
      const Offset(128, 40),
      strokeOf(_steel, 2),
    );
    canvas.drawRRect(
      RRect.fromLTRBR(111, 42, 125, 64, const Radius.circular(3)),
      fillOf(StoryInk.paper.withValues(alpha: 0.85)),
    );
    canvas.drawRect(
      const Rect.fromLTRB(112, 53, 124, 63),
      fillOf(Color.lerp(StoryInk.paper, StoryInk.marigold, 0.25)!),
    );
  }

  void _bed(Canvas canvas) {
    final frame = strokeOf(_steel, 3);
    // Head end, against the wall behind everyone.
    canvas.drawRRect(
      RRect.fromLTRBR(14, 120, 30, 200, const Radius.circular(3)),
      fillOf(_steel),
    );
    canvas.drawRect(
      const Rect.fromLTRB(22, 150, 104, 172),
      fillOf(Color.lerp(StoryInk.paper, StoryInk.teal, 0.12)!),
    );
    canvas.drawRRect(
      RRect.fromLTRBR(28, 140, 58, 154, const Radius.circular(6)),
      fillOf(StoryInk.paper),
    );
    // The blanket: a checked hospital one.
    canvas.drawRect(
      const Rect.fromLTRB(56, 146, 104, 166),
      fillOf(Color.lerp(StoryInk.teal, StoryInk.paper, 0.55)!),
    );
    canvas.drawLine(const Offset(22, 172), const Offset(104, 172), frame);
    canvas.drawLine(const Offset(36, 172), const Offset(36, 210), frame);
    canvas.drawLine(const Offset(96, 172), const Offset(96, 210), frame);
    canvas.drawLine(const Offset(52, 140), const Offset(100, 140), frame);
  }

  void _locker(Canvas canvas) {
    const box = Rect.fromLTRB(352, 160, 392, ground);
    canvas.drawRect(box, fillOf(_steel));
    canvas.drawRect(
      const Rect.fromLTRB(356, 176, 388, 200),
      fillOf(Color.lerp(_steel, StoryInk.ink, 0.15)!),
    );
    // A steel glass, and marigolds in a bottle.
    canvas.drawRect(
      const Rect.fromLTRB(358, 148, 366, 160),
      fillOf(StoryInk.paper),
    );
    canvas.drawRect(
      const Rect.fromLTRB(375, 140, 383, 160),
      fillOf(Color.lerp(StoryInk.teal, StoryInk.paper, 0.5)!),
    );
    for (final (dx, dy) in [
      (0.0, 0.0),
      (-6.0, 4.0),
      (6.0, 3.0),
      (-2.0, -6.0),
      (4.0, -5.0),
    ]) {
      canvas.drawCircle(
        Offset(379 + dx, 134 + dy),
        3.4,
        fillOf(StoryInk.marigold),
      );
    }
  }
}

/// `bg.punjab_home` and `bg.punjab_home_festival`: the courtyard of Simran's
/// family home outside Ludhiana. Whitewashed walls over exposed brick, a
/// phulkari drying on the line, a charpai, a clay tandoor, a hand pump, and
/// over the low back wall, the mustard fields. [festival] is the ninth night
/// of Bathukamma: dusk, garlands, diyas along the wall and the flower tower
/// on its brass plate in the middle of the yard.
class PunjabHomeBackdrop extends PositionComponent {
  PunjabHomeBackdrop({this.festival = false}) : super(priority: -10);

  final bool festival;

  static const double ground = 224;

  late final Picture _picture = recordPicture(_paint);

  @override
  void render(Canvas canvas) => canvas.drawPicture(_picture);

  void _paint(Canvas canvas) {
    canvas.drawRect(
      const Rect.fromLTRB(0, 0, storyWorldWidth, 120),
      Paint()
        ..shader = Gradient.linear(
          Offset.zero,
          const Offset(0, 120),
          festival
              ? [Color.lerp(storyNightSky, StoryInk.teal, 0.3)!, storyDawnPink]
              : [StoryInk.skyline, StoryInk.skylineWindow],
        ),
    );
    // The fields beyond, a band of yellow and a row of shisham trees.
    canvas.drawRect(
      const Rect.fromLTRB(0, 92, storyWorldWidth, 124),
      fillOf(festival ? Color.lerp(_mustard, StoryInk.ink, 0.25)! : _mustard),
    );
    final trees = fillOf(
      festival
          ? Color.lerp(StoryInk.leafShade, StoryInk.ink, 0.3)!
          : StoryInk.leafShade,
    );
    for (var i = 0; i < 7; i++) {
      final x = 18.0 + i * 62;
      canvas.drawCircle(Offset(x, 80), 13, trees);
      canvas.drawCircle(Offset(x + 10, 86), 10, trees);
      canvas.drawRect(Rect.fromLTRB(x - 1.5, 86, x + 1.5, 96), trees);
    }
    _walls(canvas);
    _phulkari(canvas);
    _charpai(canvas);
    _tandoor(canvas);
    _pump(canvas);
    // The yard: beaten earth, swept.
    canvas.drawRect(
      const Rect.fromLTRB(0, ground, storyWorldWidth, storyWorldHeight),
      fillOf(Color.lerp(StoryInk.khaki, StoryInk.brick, 0.15)!),
    );
    final sweep = strokeOf(
      Color.lerp(StoryInk.khaki, StoryInk.ink, 0.12)!,
      0.8,
    );
    for (var i = 0; i < 14; i++) {
      final x = 10.0 + i * 29;
      canvas.drawArc(
        Rect.fromLTWH(x, ground + 8 + (i % 3) * 7, 26, 10),
        math.pi * 1.1,
        math.pi * 0.8,
        false,
        sweep..style = PaintingStyle.stroke,
      );
    }
    if (festival) _festival(canvas);
  }

  void _walls(Canvas canvas) {
    // Low back wall, plastered, with brick showing where it has flaked.
    canvas.drawRect(
      const Rect.fromLTRB(0, 118, storyWorldWidth, ground),
      fillOf(_whitewash),
    );
    final brick = fillOf(_brickWall);
    for (final (x, y) in [
      (60.0, 150.0),
      (250.0, 136.0),
      (330.0, 176.0),
      (150.0, 190.0),
    ]) {
      for (var r = 0; r < 3; r++) {
        for (var c = 0; c < 3; c++) {
          canvas.drawRect(
            Rect.fromLTWH(x + c * 9 + (r.isOdd ? 4 : 0), y + r * 5, 8, 4),
            brick,
          );
        }
      }
    }
    canvas.drawRect(
      const Rect.fromLTRB(0, 115, storyWorldWidth, 120),
      fillOf(Color.lerp(_whitewash, StoryInk.ink, 0.15)!),
    );
    // The house door on the left: blue, as doors here are.
    canvas.drawRect(const Rect.fromLTRB(0, 96, 44, ground), fillOf(_whitewash));
    canvas.drawRect(
      const Rect.fromLTRB(8, 130, 40, ground),
      fillOf(Color.lerp(StoryInk.teal, StoryInk.paper, 0.2)!),
    );
    canvas.drawLine(
      const Offset(24, 130),
      const Offset(24, ground),
      strokeOf(Color.lerp(StoryInk.teal, StoryInk.ink, 0.4)!, 1.2),
    );
    canvas.drawCircle(const Offset(20, 180), 1.6, fillOf(_brass));
    canvas.drawCircle(const Offset(28, 180), 1.6, fillOf(_brass));
  }

  /// A phulkari on the line: orange silk-floss diamonds on a red ground.
  void _phulkari(Canvas canvas) {
    canvas.drawLine(
      const Offset(50, 104),
      const Offset(190, 108),
      strokeOf(StoryInk.ink.withValues(alpha: 0.5), 1),
    );
    const cloth = Rect.fromLTRB(70, 105, 140, 146);
    canvas.drawRect(cloth, fillOf(StoryInk.brick));
    final diamond = fillOf(StoryInk.marigold);
    for (var y = cloth.top + 6; y < cloth.bottom - 3; y += 9) {
      for (var x = cloth.left + 6; x < cloth.right - 3; x += 10) {
        canvas.drawPath(
          Path()
            ..moveTo(x, y - 3.5)
            ..lineTo(x + 3.5, y)
            ..lineTo(x, y + 3.5)
            ..lineTo(x - 3.5, y)
            ..close(),
          diamond,
        );
      }
    }
  }

  /// A charpai on its side against the wall, rope woven on a wooden frame.
  void _charpai(Canvas canvas) {
    const r = Rect.fromLTRB(214, 132, 296, 196);
    canvas.drawRect(r, fillOf(_rope));
    final weave = strokeOf(Color.lerp(_rope, StoryInk.ink, 0.25)!, 1);
    for (var x = r.left; x < r.right; x += 6) {
      canvas.drawLine(Offset(x, r.top), Offset(x + 12, r.bottom), weave);
    }
    for (var x = r.left + 12; x < r.right + 12; x += 6) {
      canvas.drawLine(Offset(x, r.top), Offset(x - 12, r.bottom), weave);
    }
    final wood = strokeOf(_woodDark, 4);
    canvas.drawRect(r, wood..style = PaintingStyle.stroke);
    canvas.drawLine(
      Offset(r.left, r.bottom),
      Offset(r.left - 4, r.bottom + 12),
      wood,
    );
    canvas.drawLine(
      Offset(r.right, r.bottom),
      Offset(r.right + 4, r.bottom + 12),
      wood,
    );
  }

  void _tandoor(Canvas canvas) {
    final clay = Color.lerp(StoryInk.brick, StoryInk.khaki, 0.35)!;
    canvas.drawPath(
      Path()
        ..moveTo(312, ground)
        ..quadraticBezierTo(306, 190, 318, 178)
        ..lineTo(348, 178)
        ..quadraticBezierTo(360, 190, 354, ground)
        ..close(),
      fillOf(clay),
    );
    canvas.drawOval(
      const Rect.fromLTRB(318, 174, 348, 182),
      fillOf(Color.lerp(clay, StoryInk.ink, 0.5)!),
    );
    // Cow-dung cakes stacked beside it, fuel for tomorrow.
    final cake = fillOf(Color.lerp(StoryInk.brickShade, StoryInk.khaki, 0.3)!);
    for (var i = 0; i < 4; i++) {
      canvas.drawOval(
        Rect.fromLTWH(362.0 + (i.isOdd ? 3 : 0), ground - 8 - i * 6, 22, 7),
        cake,
      );
    }
  }

  void _pump(Canvas canvas) {
    final iron = fillOf(Color.lerp(StoryInk.teal, StoryInk.ink, 0.55)!);
    canvas.drawRect(const Rect.fromLTRB(118, 168, 126, ground - 4), iron);
    canvas.drawRect(const Rect.fromLTRB(114, 162, 130, 170), iron);
    canvas.drawLine(
      const Offset(128, 164),
      const Offset(146, 152),
      strokeOf(iron.color, 3),
    );
    canvas.drawRect(const Rect.fromLTRB(110, 170, 120, 174), iron);
    canvas.drawRect(
      const Rect.fromLTRB(104, ground - 6, 138, ground),
      fillOf(Color.lerp(StoryInk.paper, StoryInk.ink, 0.3)!),
    );
  }

  void _festival(Canvas canvas) {
    _garland(canvas, const Offset(0, 100), const Offset(200, 104), sag: 16);
    _garland(canvas, const Offset(200, 104), const Offset(400, 100), sag: 16);
    // Diyas along the top of the wall.
    for (var x = 56.0; x < 400; x += 26) {
      canvas.drawOval(
        Rect.fromCenter(center: Offset(x, 115), width: 9, height: 4),
        fillOf(StoryInk.brickShade),
      );
      canvas.drawCircle(
        Offset(x, 110),
        7,
        Paint()
          ..shader = Gradient.radial(Offset(x, 110), 7, [
            storyLampLight.withValues(alpha: 0.7),
            storyLampLight.withValues(alpha: 0),
          ]),
      );
      canvas.drawPath(
        Path()
          ..moveTo(x - 1.6, 113)
          ..quadraticBezierTo(x, 106, x + 1.6, 113)
          ..close(),
        fillOf(storyFlameCore),
      );
    }
    // The Bathukamma on a low wooden stool in the middle of the circle.
    canvas.drawRect(
      const Rect.fromLTRB(186, ground - 12, 214, ground - 8),
      fillOf(_woodDark),
    );
    canvas.drawRect(
      const Rect.fromLTRB(188, ground - 8, 191, ground),
      fillOf(_woodDark),
    );
    canvas.drawRect(
      const Rect.fromLTRB(209, ground - 8, 212, ground),
      fillOf(_woodDark),
    );
    drawBathukamma(canvas, const Offset(200, ground - 12));
    // Petals scattered where the women will dance.
    final colours = [StoryInk.marigold, _rose, _tuberose, _purple];
    for (var i = 0; i < 40; i++) {
      canvas.drawCircle(
        Offset((i * 53 % 380) + 10.0, ground + 4 + (i * 17 % 30)),
        1.5,
        fillOf(colours[i % 4]),
      );
    }
  }
}

/// `bg.flower_market`: Ludhiana's flower market at the foot of the Ghanta
/// Ghar. Striped awnings, baskets heaped with marigolds and roses, white
/// tuberose strings hung like curtains, and the old clock tower behind.
class FlowerMarketBackdrop extends PositionComponent {
  FlowerMarketBackdrop() : super(priority: -10);

  static const double ground = 224;

  late final Picture _picture = recordPicture(_paint);

  @override
  void render(Canvas canvas) => canvas.drawPicture(_picture);

  void _paint(Canvas canvas) {
    canvas.drawRect(
      const Rect.fromLTWH(0, 0, storyWorldWidth, ground),
      Paint()
        ..shader = Gradient.linear(Offset.zero, const Offset(0, 140), [
          StoryInk.skyline,
          StoryInk.skylineWindow,
        ]),
    );
    _clockTower(canvas);
    // The buildings behind the stalls.
    final facade = [
      Color.lerp(StoryInk.paper, StoryInk.marigold, 0.3)!,
      Color.lerp(StoryInk.paper, StoryInk.teal, 0.25)!,
      Color.lerp(StoryInk.paper, StoryInk.brick, 0.3)!,
    ];
    for (var i = 0; i < 6; i++) {
      final x = i * 70.0 - 10;
      if (x + 70 > 168 && x < 232) continue;
      canvas.drawRect(
        Rect.fromLTRB(x, 70.0 + (i * 11 % 20), x + 70, 140),
        fillOf(facade[i % 3]),
      );
      for (var w = 0; w < 2; w++) {
        canvas.drawRect(
          Rect.fromLTWH(x + 14 + w * 28, 90.0 + (i * 11 % 20), 14, 18),
          fillOf(StoryInk.interior.withValues(alpha: 0.6)),
        );
      }
    }
    for (var i = 0; i < 4; i++) {
      _stall(canvas, i * 100.0 + 4, i);
    }
    canvas.drawRect(
      const Rect.fromLTRB(0, ground, storyWorldWidth, storyWorldHeight),
      fillOf(StoryInk.footpath),
    );
    // Fallen petals underfoot.
    for (var i = 0; i < 50; i++) {
      canvas.drawCircle(
        Offset((i * 47 % 396) + 2.0, ground + 3 + (i * 19 % 32)),
        1.4,
        fillOf(i % 3 == 0 ? _rose : StoryInk.marigold),
      );
    }
  }

  void _clockTower(Canvas canvas) {
    final stone = Color.lerp(StoryInk.brick, StoryInk.paper, 0.45)!;
    canvas.drawRect(const Rect.fromLTRB(182, 30, 218, 140), fillOf(stone));
    canvas.drawRect(
      const Rect.fromLTRB(178, 26, 222, 34),
      fillOf(Color.lerp(stone, StoryInk.ink, 0.2)!),
    );
    canvas.drawPath(
      Path()
        ..moveTo(180, 26)
        ..lineTo(200, 6)
        ..lineTo(220, 26)
        ..close(),
      fillOf(Color.lerp(stone, StoryInk.ink, 0.3)!),
    );
    canvas.drawCircle(const Offset(200, 50), 11, fillOf(StoryInk.paper));
    canvas.drawCircle(
      const Offset(200, 50),
      11,
      strokeOf(StoryInk.ink, 1.2)..style = PaintingStyle.stroke,
    );
    canvas.drawLine(
      const Offset(200, 50),
      const Offset(200, 42),
      strokeOf(StoryInk.ink, 1.4),
    );
    canvas.drawLine(
      const Offset(200, 50),
      const Offset(205, 53),
      strokeOf(StoryInk.ink, 1.4),
    );
    for (var y = 72.0; y < 130; y += 22) {
      canvas.drawRRect(
        RRect.fromLTRBR(194, y, 206, y + 14, const Radius.circular(6)),
        fillOf(Color.lerp(stone, StoryInk.ink, 0.35)!),
      );
    }
  }

  void _stall(Canvas canvas, double x, int i) {
    // The awning, striped.
    final stripe = i.isEven ? StoryInk.brick : StoryInk.teal;
    for (var s = 0; s < 6; s++) {
      canvas.drawPath(
        Path()
          ..moveTo(x + s * 16, 118)
          ..lineTo(x + s * 16 + 16, 118)
          ..lineTo(x + s * 16 + 18, 134)
          ..lineTo(x + s * 16 - 2, 134)
          ..close(),
        fillOf(s.isEven ? stripe : StoryInk.paper),
      );
    }
    canvas.drawRect(
      Rect.fromLTRB(x + 2, 134, x + 4, ground),
      fillOf(_woodDark),
    );
    canvas.drawRect(
      Rect.fromLTRB(x + 90, 134, x + 92, ground),
      fillOf(_woodDark),
    );
    // Tuberose strings hanging from the awning edge.
    for (var s = 0; s < 5; s++) {
      final sx = x + 12 + s * 17;
      for (var y = 138.0; y < 162; y += 3.2) {
        canvas.drawCircle(Offset(sx, y), 1.5, fillOf(_tuberose));
      }
      canvas.drawCircle(
        Offset(sx, 164),
        2,
        fillOf(i.isOdd ? _rose : StoryInk.marigold),
      );
    }
    // The table, and three heaped baskets.
    canvas.drawRect(Rect.fromLTRB(x, 186, x + 94, 192), fillOf(_woodDark));
    final heaps = [
      [StoryInk.marigold, StoryInk.marigoldShade],
      [_rose, Color.lerp(_rose, StoryInk.ink, 0.2)!],
      [Color.lerp(StoryInk.marigold, StoryInk.paper, 0.3)!, StoryInk.marigold],
      [_purple, _tuberose],
    ];
    for (var b = 0; b < 3; b++) {
      final cx = x + 16 + b * 31;
      final heap = heaps[(i + b) % heaps.length];
      canvas.drawPath(
        Path()
          ..moveTo(cx - 13, 186)
          ..lineTo(cx - 10, 172)
          ..lineTo(cx + 10, 172)
          ..lineTo(cx + 13, 186)
          ..close(),
        fillOf(_rope),
      );
      for (var f = 0; f < 9; f++) {
        canvas.drawCircle(
          Offset(cx - 9 + (f % 4) * 6, 170 - (f ~/ 4) * 4.0),
          3.4,
          fillOf(heap[f % 2]),
        );
      }
    }
  }
}

/// `bg.canal_night`: the bank of the Sirhind canal on the last night of
/// Bathukamma. Eucalyptus against a deep sky, the moon in the water, and
/// the grassy bank where the women stand to let the flowers go.
class CanalNightBackdrop extends PositionComponent {
  CanalNightBackdrop() : super(priority: -10);

  static const double ground = 224;

  /// Where the water's far edge and near edge fall.
  static const double waterTop = 128, waterBottom = 186;

  late final Picture _picture = recordPicture(_paint);

  @override
  void render(Canvas canvas) => canvas.drawPicture(_picture);

  void _paint(Canvas canvas) {
    canvas.drawRect(
      const Rect.fromLTWH(0, 0, storyWorldWidth, waterTop),
      Paint()
        ..shader = Gradient.linear(Offset.zero, const Offset(0, waterTop), [
          storyNightSky,
          Color.lerp(storyNightSky, StoryInk.teal, 0.45)!,
        ]),
    );
    final star = fillOf(StoryInk.paper.withValues(alpha: 0.7));
    for (var i = 0; i < 26; i++) {
      canvas.drawCircle(
        Offset((i * 61 % 400).toDouble(), (i * 23 % 80) + 6.0),
        0.8,
        star,
      );
    }
    canvas.drawCircle(const Offset(318, 34), 11, fillOf(StoryInk.paper));
    // Far bank and its eucalyptus.
    final dark = Color.lerp(storyNightSky, StoryInk.ink, 0.5)!;
    canvas.drawRect(
      const Rect.fromLTRB(0, 116, storyWorldWidth, waterTop),
      fillOf(dark),
    );
    for (var i = 0; i < 9; i++) {
      final x = 14.0 + i * 46;
      final h = 54.0 + (i * 17 % 30);
      canvas.drawRect(
        Rect.fromLTRB(x - 1.5, 116 - h * 0.5, x + 1.5, 118),
        fillOf(dark),
      );
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(x, 116 - h * 0.62),
          width: 22,
          height: h * 0.7,
        ),
        fillOf(dark),
      );
    }
    // The water, the moon broken up in it.
    canvas.drawRect(
      const Rect.fromLTRB(0, waterTop, storyWorldWidth, waterBottom),
      Paint()
        ..shader = Gradient.linear(
          const Offset(0, waterTop),
          const Offset(0, waterBottom),
          [
            Color.lerp(storyNightSky, StoryInk.teal, 0.35)!,
            Color.lerp(storyNightSky, StoryInk.ink, 0.3)!,
          ],
        ),
    );
    final glint = strokeOf(StoryInk.paper.withValues(alpha: 0.55), 1.4);
    for (var i = 0; i < 6; i++) {
      final y = waterTop + 6 + i * 8;
      final w = 18.0 - i * 2;
      canvas.drawLine(Offset(318 - w, y), Offset(318 + w, y), glint);
    }
    final ripple = strokeOf(StoryInk.paper.withValues(alpha: 0.14), 1);
    for (var i = 0; i < 18; i++) {
      final x = (i * 71 % 380).toDouble();
      final y = waterTop + 4 + (i * 13 % 50);
      canvas.drawLine(Offset(x, y), Offset(x + 16, y), ripple);
    }
    // Near bank: grass going down to the water, a few reeds.
    final grass = Color.lerp(StoryInk.leafShade, storyNightSky, 0.45)!;
    canvas.drawPath(
      Path()
        ..moveTo(0, waterBottom)
        ..quadraticBezierTo(200, waterBottom - 6, storyWorldWidth, waterBottom)
        ..lineTo(storyWorldWidth, storyWorldHeight)
        ..lineTo(0, storyWorldHeight)
        ..close(),
      fillOf(grass),
    );
    final reed = strokeOf(Color.lerp(grass, StoryInk.ink, 0.3)!, 1.3);
    for (var i = 0; i < 22; i++) {
      final x = 6.0 + i * 18 + (i % 3) * 3;
      canvas.drawLine(
        Offset(x, waterBottom + 2),
        Offset(x - 3, waterBottom - 12 - (i % 4) * 3),
        reed,
      );
    }
    // Petals left on the steps by the women before.
    for (var i = 0; i < 18; i++) {
      canvas.drawCircle(
        Offset((i * 59 % 390) + 5.0, ground + 6 + (i * 11 % 24)),
        1.3,
        fillOf((i.isEven ? StoryInk.marigold : _rose).withValues(alpha: 0.8)),
      );
    }
  }
}

/// The marigold Bathukamma on the canal, a diya burning in its heart,
/// bobbing as the current takes it.
class FloatingBathukamma extends IdleBit {
  FloatingBathukamma()
    : super(seconds: 4, chance: 0.9, position: Vector2(150, 166), priority: -8);

  @override
  void render(Canvas canvas) {
    final bob = math.sin(t * math.pi * 2) * 1.6;
    canvas.drawCircle(
      Offset(0, -18 + bob),
      30,
      Paint()
        ..shader = Gradient.radial(Offset(0, -18 + bob), 30, [
          storyLampLight.withValues(alpha: 0.45),
          storyLampLight.withValues(alpha: 0),
        ]),
    );
    drawBathukamma(canvas, Offset(0, bob), scale: 0.75);
    canvas.drawPath(
      Path()
        ..moveTo(-2, -32 + bob)
        ..quadraticBezierTo(0, -40 + bob, 2, -32 + bob)
        ..close(),
      fillOf(storyFlameCore),
    );
    // Its reflection, broken.
    final glow = strokeOf(storyLampLight.withValues(alpha: 0.4), 1.4);
    for (var i = 0; i < 3; i++) {
      final w = 10.0 - i * 3;
      canvas.drawLine(Offset(-w, 6.0 + i * 5), Offset(w, 6.0 + i * 5), glow);
    }
  }
}
