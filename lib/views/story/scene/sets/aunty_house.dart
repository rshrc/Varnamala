import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:words625/views/story/scene/engine/idle_bit.dart';
import 'package:words625/views/story/scene/engine/story_actor.dart';
import 'package:words625/views/story/scene/engine/story_palette.dart';

/// When the house is seen.
enum AuntyHouseTime { day, dawn, night, rain, pongal }

/// `bg.aunty_house` (and `_dawn`, `_night`, `_rain`, `_pongal`): Lakshmi
/// aunty's house in Mylapore. An old two-storey house in lime-washed yellow:
/// a red-oxide thinnai under a tiled roof, a carved door with a brass
/// knocker, green shutters, and upstairs, up an outside staircase, the room
/// with the big window that becomes Riya's. Out front, a grill gate with a
/// To-Let board, a tulsi maadam, a coconut tree leaning over the wall, and
/// the street where the kolam is drawn every dawn.
class AuntyHouseBackdrop extends PositionComponent {
  AuntyHouseBackdrop({this.time = AuntyHouseTime.day, this.toLet = true})
    : super(priority: -10);

  final AuntyHouseTime time;

  /// The To-Let board, up until Riya moves in.
  final bool toLet;

  /// Where feet meet the street.
  static const double ground = 222;

  late final Picture _picture = () {
    final recorder = PictureRecorder();
    _paint(Canvas(recorder));
    return recorder.endRecording();
  }();

  @override
  void render(Canvas canvas) => canvas.drawPicture(_picture);

  static final _wall = Color.lerp(StoryInk.paper, StoryInk.marigold, 0.3)!;
  static final _wallShade = Color.lerp(_wall, StoryInk.ink, 0.12)!;
  static final _oxide = Color.lerp(StoryInk.brick, StoryInk.brickShade, 0.4)!;
  static final _shutter = Color.lerp(StoryInk.leaf, StoryInk.teal, 0.3)!;
  static final _wood = Color.lerp(StoryInk.brickShade, StoryInk.ink, 0.25)!;

  void _paint(Canvas canvas) {
    _sky(canvas);
    _neighbours(canvas);
    _house(canvas);
    _stairs(canvas);
    _coconut(canvas);
    _compound(canvas);
    _street(canvas);
    if (time == AuntyHouseTime.pongal) _pongal(canvas);
  }

  void _sky(Canvas canvas) {
    const all = Rect.fromLTWH(0, 0, storyWorldWidth, storyWorldHeight);
    switch (time) {
      case AuntyHouseTime.dawn:
        canvas.drawRect(
          all,
          Paint()
            ..shader = Gradient.linear(
              const Offset(0, 0),
              const Offset(0, 170),
              [
                Color.lerp(storyDawnPink, StoryInk.teal, 0.25)!,
                storyDawnPink,
                storyDawnGold,
              ],
              [0, 0.55, 1],
            ),
        );
      case AuntyHouseTime.night:
        canvas.drawRect(all, Paint()..color = storyNightSky);
        final star = Paint()..color = StoryInk.paper.withValues(alpha: 0.7);
        for (final (x, y) in [
          (40.0, 20.0),
          (120.0, 36.0),
          (300.0, 16.0),
          (360.0, 44.0),
          (220.0, 26.0),
        ]) {
          canvas.drawCircle(Offset(x, y), 1, star);
        }
        canvas.drawCircle(
          const Offset(340, 34),
          11,
          Paint()..color = StoryInk.paper,
        );
      case AuntyHouseTime.rain:
        canvas.drawRect(
          all,
          Paint()..color = Color.lerp(StoryInk.paper, StoryInk.ink, 0.28)!,
        );
      case AuntyHouseTime.day || AuntyHouseTime.pongal:
        canvas.drawRect(all, Paint()..color = StoryInk.paper);
        final cloud = Paint()
          ..color = const Color(0xFFFFFFFF).withValues(alpha: 0.85);
        for (final (x, y) in [(70.0, 28.0), (330.0, 20.0)]) {
          canvas.drawOval(
            Rect.fromCenter(center: Offset(x, y), width: 46, height: 11),
            cloud,
          );
          canvas.drawCircle(Offset(x - 8, y - 5), 8, cloud);
          canvas.drawCircle(Offset(x + 6, y - 6), 9, cloud);
        }
    }
  }

  /// The houses either side, simpler and paler, so this one stands forward.
  void _neighbours(Canvas canvas) {
    final pale = Paint()..color = Color.lerp(StoryInk.skyline, _wall, 0.3)!;
    canvas.drawRect(const Rect.fromLTRB(0, 92, 46, 196), pale);
    canvas.drawRect(const Rect.fromLTRB(340, 80, 400, 196), pale);
    final window = Paint()
      ..color = Color.lerp(StoryInk.skyline, StoryInk.ink, 0.18)!;
    for (final x in [10.0, 26.0]) {
      canvas.drawRect(Rect.fromLTWH(x, 108, 8, 12), window);
      canvas.drawRect(Rect.fromLTWH(x, 140, 8, 12), window);
    }
    for (final x in [352.0, 372.0]) {
      canvas.drawRect(Rect.fromLTWH(x, 96, 9, 13), window);
      canvas.drawRect(Rect.fromLTWH(x, 130, 9, 13), window);
    }
    // A black water tank on the neighbour's roof.
    canvas.drawRRect(
      RRect.fromLTRBR(352, 60, 378, 80, const Radius.circular(3)),
      Paint()..color = Color.lerp(StoryInk.ink, StoryInk.paper, 0.15)!,
    );
  }

  void _house(Canvas canvas) {
    // Upper floor: Riya's room, narrower, set back.
    canvas.drawRect(
      const Rect.fromLTRB(150, 70, 300, 120),
      Paint()..color = _wall,
    );
    canvas.drawRect(
      const Rect.fromLTRB(276, 70, 300, 120),
      Paint()..color = _wallShade,
    );
    // Its flat roof's parapet.
    canvas.drawRect(
      const Rect.fromLTRB(146, 64, 304, 71),
      Paint()..color = _paperish,
    );
    // The big window, with its green shutters thrown open.
    final frame = const Rect.fromLTRB(190, 80, 236, 112);
    canvas.drawRect(frame, Paint()..color = _wood);
    canvas.drawRect(
      frame.deflate(2.4),
      Paint()..color = Color.lerp(StoryInk.windshield, StoryInk.ink, 0.15)!,
    );
    final bar = Paint()
      ..color = _wood
      ..strokeWidth = 1.1;
    for (var x = frame.left + 7; x < frame.right - 3; x += 7) {
      canvas.drawLine(
        Offset(x, frame.top + 2),
        Offset(x, frame.bottom - 2),
        bar,
      );
    }
    for (final (l, r) in [(178.0, 190.0), (236.0, 248.0)]) {
      canvas.drawRect(Rect.fromLTRB(l, 80, r, 112), Paint()..color = _shutter);
      for (var y = 83.0; y < 110; y += 4) {
        canvas.drawLine(
          Offset(l + 1.5, y),
          Offset(r - 1.5, y),
          Paint()
            ..color = StoryInk.ink.withValues(alpha: 0.18)
            ..strokeWidth = 1,
        );
      }
    }
    // The tiled roof over the thinnai: terracotta, sloping toward the street.
    canvas.drawPath(
      Path()
        ..moveTo(52, 132)
        ..lineTo(320, 132)
        ..lineTo(334, 146)
        ..lineTo(38, 146)
        ..close(),
      Paint()..color = StoryInk.brick,
    );
    final tileLine = Paint()
      ..color = StoryInk.brickShade
      ..strokeWidth = 1;
    for (var x = 54.0; x < 330; x += 7) {
      canvas.drawLine(Offset(x, 133), Offset(x - 8, 145), tileLine);
    }
    // Ground floor wall behind the thinnai.
    canvas.drawRect(
      const Rect.fromLTRB(56, 120, 316, 196),
      Paint()..color = _wall,
    );
    canvas.drawRect(
      const Rect.fromLTRB(56, 146, 316, 152),
      Paint()..color = StoryInk.ink.withValues(alpha: 0.12),
    );
    // The carved front door and its brass knocker.
    const door = Rect.fromLTRB(170, 150, 202, 196);
    canvas.drawRect(door.inflate(2.4), Paint()..color = _paperish);
    canvas.drawRect(door, Paint()..color = _wood);
    final carving = Paint()
      ..color = Color.lerp(_wood, StoryInk.marigold, 0.3)!
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    canvas.drawRect(const Rect.fromLTRB(173, 153, 185, 172), carving);
    canvas.drawRect(const Rect.fromLTRB(187, 153, 199, 172), carving);
    canvas.drawRect(const Rect.fromLTRB(173, 175, 185, 193), carving);
    canvas.drawRect(const Rect.fromLTRB(187, 175, 199, 193), carving);
    canvas.drawCircle(
      const Offset(186, 174),
      2.2,
      Paint()..color = StoryInk.marigold,
    );
    // Mango-leaf thoranam across the top of the door.
    final leaf = Paint()..color = StoryInk.leaf;
    for (var x = 170.0; x <= 202; x += 4) {
      canvas.drawPath(
        Path()
          ..moveTo(x - 1.6, 148)
          ..quadraticBezierTo(x, 156, x + 1.6, 148)
          ..close(),
        leaf,
      );
    }
    // Windows either side of the door, shutters and grills.
    for (final l in [88.0, 250.0]) {
      final w = Rect.fromLTWH(l, 156, 34, 26);
      canvas.drawRect(w, Paint()..color = _wood);
      canvas.drawRect(
        w.deflate(2),
        Paint()..color = Color.lerp(StoryInk.interior, _wood, 0.3)!,
      );
      for (var x = w.left + 5; x < w.right - 2; x += 5) {
        canvas.drawLine(Offset(x, w.top + 2), Offset(x, w.bottom - 2), bar);
      }
      canvas.drawRect(
        Rect.fromLTWH(l - 9, 156, 9, 26),
        Paint()..color = _shutter,
      );
      canvas.drawRect(
        Rect.fromLTWH(l + 34, 156, 9, 26),
        Paint()..color = _shutter,
      );
    }
    // The thinnai: the raised red-oxide verandah seat along the front,
    // and the two pillars that hold the roof.
    canvas.drawRect(
      const Rect.fromLTRB(46, 184, 162, 196),
      Paint()..color = _oxide,
    );
    canvas.drawRect(
      const Rect.fromLTRB(210, 184, 326, 196),
      Paint()..color = _oxide,
    );
    canvas.drawRect(
      const Rect.fromLTRB(46, 184, 162, 186.4),
      Paint()..color = StoryInk.paper.withValues(alpha: 0.3),
    );
    canvas.drawRect(
      const Rect.fromLTRB(210, 184, 326, 186.4),
      Paint()..color = StoryInk.paper.withValues(alpha: 0.3),
    );
    for (final x in [60.0, 158.0, 214.0, 312.0]) {
      canvas.drawRect(
        Rect.fromLTWH(x - 3, 146, 6, 38),
        Paint()..color = _paperish,
      );
      canvas.drawRect(
        Rect.fromLTWH(x - 4.4, 146, 8.8, 4),
        Paint()..color = _wallShade,
      );
    }
  }

  /// The outside staircase up to Riya's room, against the right-hand wall.
  void _stairs(Canvas canvas) {
    final step = Paint()
      ..color = Color.lerp(StoryInk.footpath, StoryInk.ink, 0.1)!;
    for (var i = 0; i < 9; i++) {
      final y = 120 + i * 8.0;
      canvas.drawRect(Rect.fromLTWH(300 + i * 2.4, y, 24, 4), step);
    }
    canvas.drawLine(
      const Offset(300, 116),
      const Offset(324, 190),
      Paint()
        ..color = StoryInk.ink.withValues(alpha: 0.55)
        ..strokeWidth = 1.2,
    );
  }

  /// A coconut palm in the compound, leaning out over the wall.
  void _coconut(Canvas canvas) {
    final trunk = Paint()
      ..color = Color.lerp(StoryInk.khakiShade, StoryInk.brickShade, 0.3)!
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    canvas.drawPath(
      Path()
        ..moveTo(30, 206)
        ..quadraticBezierTo(22, 130, 44, 56),
      trunk,
    );
    final ring = Paint()
      ..color = StoryInk.ink.withValues(alpha: 0.2)
      ..strokeWidth = 1;
    for (var t = 0.1; t < 0.95; t += 0.09) {
      final y = 206 - t * 150;
      final x = 30 - 8 * math.sin(t * math.pi) + 14 * t;
      canvas.drawLine(Offset(x - 3, y), Offset(x + 3, y - 1), ring);
    }
    final frond = Paint()
      ..color = time == AuntyHouseTime.night
          ? Color.lerp(StoryInk.leafShade, storyNightSky, 0.4)!
          : StoryInk.leaf
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.4
      ..strokeCap = StrokeCap.round;
    for (final (dx, dy) in [
      (-40.0, 14.0),
      (-30.0, 30.0),
      (36.0, 18.0),
      (44.0, 2.0),
      (-12.0, -22.0),
      (18.0, -20.0),
      (2.0, 34.0),
    ]) {
      canvas.drawPath(
        Path()
          ..moveTo(44, 56)
          ..quadraticBezierTo(
            44 + dx * 0.6,
            56 + dy * 0.2 - 10,
            44 + dx,
            56 + dy,
          ),
        frond,
      );
    }
    final nut = Paint()..color = StoryInk.leafShade;
    for (final (x, y) in [(40.0, 62.0), (47.0, 63.0), (43.0, 68.0)]) {
      canvas.drawCircle(Offset(x, y), 3.4, nut);
    }
  }

  /// The compound wall, the grill gate standing open, the To-Let board on
  /// it, the tulsi maadam inside, and a hibiscus bush.
  void _compound(Canvas canvas) {
    final wall = Paint()..color = Color.lerp(_wall, StoryInk.paper, 0.3)!;
    canvas.drawRect(const Rect.fromLTRB(0, 196, 156, 214), wall);
    canvas.drawRect(const Rect.fromLTRB(216, 196, 400, 214), wall);
    canvas.drawRect(
      const Rect.fromLTRB(0, 194, 156, 197),
      Paint()..color = _wallShade,
    );
    canvas.drawRect(
      const Rect.fromLTRB(216, 194, 400, 197),
      Paint()..color = _wallShade,
    );
    // The tulsi maadam, peeking over the wall: a little painted pedestal.
    canvas.drawRect(
      const Rect.fromLTRB(110, 172, 128, 196),
      Paint()..color = _paperish,
    );
    canvas.drawRect(
      const Rect.fromLTRB(108, 168, 130, 173),
      Paint()..color = StoryInk.brick,
    );
    canvas.drawRect(
      const Rect.fromLTRB(114, 178, 124, 190),
      Paint()..color = StoryInk.brick.withValues(alpha: 0.4),
    );
    final tulsi = Paint()..color = StoryInk.leaf;
    for (final (x, y, r) in [
      (119.0, 160.0, 6.0),
      (113.0, 164.0, 4.4),
      (125.0, 164.0, 4.4),
    ]) {
      canvas.drawCircle(Offset(x, y), r, tulsi);
    }
    // Hibiscus by the gate.
    for (final (x, y, r) in [
      (236.0, 184.0, 9.0),
      (248.0, 180.0, 8.0),
      (228.0, 190.0, 7.0),
    ]) {
      canvas.drawCircle(Offset(x, y), r, Paint()..color = StoryInk.leafShade);
    }
    for (final (x, y) in [(234.0, 180.0), (247.0, 176.0), (229.0, 188.0)]) {
      canvas.drawCircle(Offset(x, y), 2.4, Paint()..color = StoryInk.brick);
    }
    // The gate: two grill leaves standing open.
    final grill = Paint()
      ..color = StoryInk.ink.withValues(alpha: 0.75)
      ..strokeWidth = 1.2;
    for (final (from, to) in [(156.0, 170.0), (202.0, 216.0)]) {
      canvas.drawRect(
        Rect.fromLTRB(from, 184, to, 214),
        Paint()
          ..color = StoryInk.ink.withValues(alpha: 0.75)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4,
      );
      for (var x = from + 3; x < to; x += 3.5) {
        canvas.drawLine(Offset(x, 185), Offset(x, 213), grill);
      }
    }
    if (toLet) {
      // The To-Let board, hung on the gate with wire: red border, blank, as
      // signboard text comes from the telling.
      canvas.drawRect(
        const Rect.fromLTRB(200, 172, 226, 186),
        Paint()..color = StoryInk.paper,
      );
      canvas.drawRect(
        const Rect.fromLTRB(200, 172, 226, 186),
        Paint()
          ..color = StoryInk.brick
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6,
      );
      canvas.drawRect(
        const Rect.fromLTRB(204, 177, 222, 181),
        Paint()..color = StoryInk.brick.withValues(alpha: 0.6),
      );
    }
  }

  void _street(Canvas canvas) {
    canvas.drawRect(
      const Rect.fromLTRB(0, 214, storyWorldWidth, storyWorldHeight),
      Paint()..color = Color.lerp(StoryInk.footpath, StoryInk.khaki, 0.25)!,
    );
    canvas.drawRect(
      const Rect.fromLTRB(0, 214, storyWorldWidth, 217),
      Paint()..color = StoryInk.ink.withValues(alpha: 0.12),
    );
    // A wash of water in front of the gate: the street swept and sprinkled
    // before the kolam, every morning.
    canvas.drawOval(
      const Rect.fromLTRB(130, 222, 270, 256),
      Paint()..color = StoryInk.ink.withValues(alpha: 0.06),
    );
  }

  /// Pongal: sugarcane stalks against the wall, the pot boiling over on its
  /// three stones, turmeric leaves tied round its neck.
  void _pongal(Canvas canvas) {
    final cane = Paint()
      ..color = Color.lerp(StoryInk.brickShade, StoryInk.leafShade, 0.3)!
      ..strokeWidth = 3.4
      ..strokeCap = StrokeCap.round;
    for (final (x, lean) in [
      (140.0, -6.0),
      (146.0, -2.0),
      (226.0, 4.0),
      (232.0, 8.0),
    ]) {
      canvas.drawLine(Offset(x, 214), Offset(x + lean, 150), cane);
      canvas.drawPath(
        Path()
          ..moveTo(x + lean, 150)
          ..quadraticBezierTo(x + lean - 10, 140, x + lean - 16, 146),
        Paint()
          ..color = StoryInk.leaf
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
    }
    // The pot, on the street to the right, boiling over.
    const pot = Offset(278, 236);
    for (final dx in [-10.0, 0.0, 10.0]) {
      canvas.drawRect(
        Rect.fromCenter(center: pot + Offset(dx, 10), width: 6, height: 8),
        Paint()..color = StoryInk.brickShade,
      );
    }
    canvas.drawOval(
      Rect.fromCenter(center: pot, width: 26, height: 22),
      Paint()..color = Color.lerp(StoryInk.brick, StoryInk.marigold, 0.3)!,
    );
    canvas.drawOval(
      Rect.fromCenter(center: pot + const Offset(0, -10), width: 18, height: 6),
      Paint()..color = StoryInk.paper,
    );
    for (final dx in [-6.0, 0.0, 6.0]) {
      canvas.drawOval(
        Rect.fromCenter(center: pot + Offset(dx, -6), width: 5, height: 9),
        Paint()..color = StoryInk.paper,
      );
    }
    canvas.drawLine(
      pot + const Offset(-11, -3),
      pot + const Offset(11, -3),
      Paint()
        ..color = StoryInk.leaf
        ..strokeWidth = 2.4,
    );
  }
}

/// Paper with a little lime in it, for the pillars and the door surround.
final _paperish = Color.lerp(StoryInk.paper, const Color(0xFFFFFFFF), 0.5)!;

/// The kolam at the gate, in rice-flour white: a grid of dots and the loops
/// round them. Cues: `draw` sweeps it in line by line, `smudge` puts a foot
/// through it, `fix` adds the one dot a crooked kolam was missing.
class Kolam extends StoryActor {
  Kolam({required super.actorId, bool drawn = true, this.crooked = false})
    : _drawn = drawn ? 1 : 0,
      super(
        linkColor: StoryInk.marigold,
        position: Vector2(200, 238),
        priority: -4,
      );

  /// Riya's first kolam: lines a little off, one dot missing until `fix`.
  final bool crooked;

  double _drawn;
  double _drawSpeed = 0;
  bool _smudged = false;
  bool _fixed = false;
  double _fixGlow = 0;

  @override
  Offset get glowCentre => Offset.zero;
  @override
  double get glowRadius => 40;
  @override
  Vector2 get bubbleAnchor => Vector2(0, -10);

  @override
  double perform(String anim, double seconds) {
    switch (anim) {
      case 'draw':
        _drawn = 0;
        _drawSpeed = 1 / math.max(0.5, seconds);
        return game.reducedMotion ? 0 : seconds;
      case 'smudge':
        _smudged = true;
        return 0.3;
      case 'fix':
        _fixed = true;
        _fixGlow = 1;
        return 1.2;
      default:
        return 0;
    }
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (_drawSpeed > 0) {
      _drawn = math.min(1, _drawn + dt * _drawSpeed);
      if (_drawn >= 1) _drawSpeed = 0;
    }
    if (game.reducedMotion && _drawSpeed > 0) {
      _drawn = 1;
      _drawSpeed = 0;
    }
    if (_fixGlow > 0) _fixGlow = math.max(0, _fixGlow - dt);
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    // Seen from the street at a low angle: squash the pattern flat.
    canvas.save();
    canvas.scale(1, 0.42);
    final chalk = Paint()
      ..color = const Color(0xFFFFFFFF).withValues(alpha: 0.95)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;
    const n = 5;
    const step = 13.0;
    final wobble = crooked ? 2.6 : 0.0;
    final dots = <Offset>[];
    for (var i = 0; i < n; i++) {
      for (var j = 0; j < n; j++) {
        if ((i - 2).abs() + (j - 2).abs() > 2) continue; // a diamond of dots
        if (crooked && !_fixed && i == 1 && j == 2) continue;
        final w = crooked ? math.sin(i * 7.1 + j * 3.3) * wobble : 0.0;
        dots.add(Offset((j - 2) * step + w, (i - 2) * step - w * 0.6));
      }
    }
    // Loops round each dot, appearing in order as it is drawn.
    final shown = (dots.length * _drawn).ceil();
    for (final (k, d) in dots.indexed) {
      if (k >= shown) break;
      canvas.drawCircle(d, step * 0.46, chalk);
    }
    // The outer petals, once the dots are done.
    if (_drawn >= 1) {
      for (var q = 0; q < 4; q++) {
        final a = q * math.pi / 2;
        final tip = Offset(math.cos(a), math.sin(a)) * (step * 3.3);
        canvas.drawPath(
          Path()
            ..moveTo(
              math.cos(a + 0.5) * step * 2.2,
              math.sin(a + 0.5) * step * 2.2,
            )
            ..quadraticBezierTo(
              tip.dx,
              tip.dy,
              math.cos(a - 0.5) * step * 2.2,
              math.sin(a - 0.5) * step * 2.2,
            ),
          chalk,
        );
      }
    }
    final dot = Paint()..color = const Color(0xFFFFFFFF);
    for (final (k, d) in dots.indexed) {
      if (k >= shown) break;
      canvas.drawCircle(d, 1.8, dot);
    }
    if (_fixGlow > 0) {
      canvas.drawCircle(
        const Offset(0, -step),
        8,
        Paint()..color = StoryInk.marigold.withValues(alpha: 0.5 * _fixGlow),
      );
    }
    if (_smudged) {
      // A footprint dragged through the loops.
      canvas.drawOval(
        Rect.fromCenter(center: const Offset(8, 4), width: 14, height: 26),
        Paint()..color = Color.lerp(StoryInk.footpath, StoryInk.khaki, 0.3)!,
      );
      canvas.drawOval(
        Rect.fromCenter(center: const Offset(8, 4), width: 10, height: 22),
        Paint()..color = StoryInk.brickShade.withValues(alpha: 0.25),
      );
    }
    canvas.restore();
  }
}

/// A crow on the compound wall, hopping and cocking its head.
class WallCrow extends IdleBit {
  WallCrow() : super(seconds: 1.2, chance: 0.6, position: Vector2(276, 194));

  @override
  void render(Canvas canvas) {
    final hop = math.sin(t * math.pi) * 3;
    final ink = Paint()..color = StoryInk.ink;
    canvas.save();
    canvas.translate(t * 6, -hop);
    canvas.drawOval(const Rect.fromLTRB(-6, -8, 4, -1), ink);
    canvas.drawCircle(const Offset(4, -9), 3, ink);
    canvas.drawPath(
      Path()
        ..moveTo(6.6, -9.4)
        ..lineTo(10, -8.6)
        ..lineTo(6.6, -7.8)
        ..close(),
      Paint()..color = Color.lerp(StoryInk.ink, StoryInk.paper, 0.3)!,
    );
    canvas.drawCircle(
      const Offset(4.6, -9.8),
      0.7,
      Paint()..color = StoryInk.paper,
    );
    canvas.drawLine(
      const Offset(-6, -4),
      const Offset(-10, -2),
      ink..strokeWidth = 2,
    );
    canvas.drawLine(
      const Offset(-1, -1),
      const Offset(-1, 1.6),
      ink..strokeWidth = 0.8,
    );
    canvas.drawLine(const Offset(1.4, -1), const Offset(1.4, 1.6), ink);
    canvas.restore();
  }
}
