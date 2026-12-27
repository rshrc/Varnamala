import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:words625/views/story/scene/engine/idle_bit.dart';
import 'package:words625/views/story/scene/engine/paint_kit.dart';
import 'package:words625/views/story/scene/engine/story_palette.dart';

/// `bg.irani_cafe` (and `_night`): Salim bhai's Irani café near the
/// Charminar. Checked floor, bentwood chairs at marble-topped tables, a
/// glass counter of Osmania biscuits, a brass tea urn, the founder's photo
/// above the till, and through the tall arched window, the Charminar.
class IraniCafeBackdrop extends PositionComponent {
  IraniCafeBackdrop({this.night = false}) : super(priority: -10);

  final bool night;

  static const double ground = 226;

  late final Picture _picture = recordPicture(_paint);

  @override
  void render(Canvas canvas) => canvas.drawPicture(_picture);

  static final _upper = Color.lerp(StoryInk.paper, StoryInk.leaf, 0.22)!;
  static final _dado = Color.lerp(StoryInk.teal, StoryInk.ink, 0.25)!;
  static final _wood = Color.lerp(StoryInk.brickShade, StoryInk.ink, 0.3)!;
  static final _marble = Color.lerp(StoryInk.paper, StoryInk.skyline, 0.5)!;
  static final _brass = Color.lerp(StoryInk.marigold, StoryInk.brick, 0.25)!;
  static final _stone = Color.lerp(StoryInk.khaki, StoryInk.paper, 0.2)!;

  void _paint(Canvas canvas) {
    // Walls: mint above, a dark green dado below, a wooden rail between.
    canvas.drawRect(
      const Rect.fromLTWH(0, 0, storyWorldWidth, ground),
      fillOf(_upper),
    );
    canvas.drawRect(
      const Rect.fromLTRB(0, 150, storyWorldWidth, ground),
      fillOf(_dado),
    );
    canvas.drawRect(
      const Rect.fromLTRB(0, 146, storyWorldWidth, 151),
      fillOf(_wood),
    );

    _window(canvas);
    _photosAndClock(canvas);
    _counter(canvas);
    _tables(canvas);
    _floor(canvas);
    _lamps(canvas);
  }

  /// The arched window, and the Charminar standing in it.
  void _window(Canvas canvas) {
    const left = 22.0, right = 138.0, top = 26.0, bottom = 140.0;
    final opening = Path()
      ..moveTo(left, bottom)
      ..lineTo(left, top + 40)
      ..arcToPoint(
        const Offset(right, top + 40),
        radius: const Radius.circular(58),
      )
      ..lineTo(right, bottom)
      ..close();
    canvas.save();
    canvas.clipPath(opening);
    canvas.drawRect(
      const Rect.fromLTRB(left, top, right, bottom),
      Paint()
        ..shader = Gradient.linear(
          const Offset(0, top),
          const Offset(0, bottom),
          night
              ? [storyNightSky, Color.lerp(storyNightSky, StoryInk.teal, 0.4)!]
              : [StoryInk.skylineWindow, storyDawnGold],
        ),
    );
    if (night) {
      for (final (x, y) in [
        (40.0, 50.0),
        (70.0, 40.0),
        (120.0, 58.0),
        (100.0, 34.0),
      ]) {
        canvas.drawCircle(
          Offset(x, y),
          0.9,
          fillOf(StoryInk.paper.withValues(alpha: 0.8)),
        );
      }
    }
    _charminar(canvas, const Offset(80, bottom));
    canvas.restore();
    // Frame and glazing bars.
    canvas.drawPath(opening, strokeOf(_wood, 5));
    final bar = strokeOf(_wood, 2);
    canvas.drawLine(const Offset(80, top - 18), const Offset(80, bottom), bar);
    canvas.drawLine(const Offset(left, 100), const Offset(right, 100), bar);
    canvas.drawRect(
      const Rect.fromLTRB(left - 6, bottom, right + 6, bottom + 6),
      fillOf(_wood),
    );
  }

  /// Four minarets, the great arch, the little domes. Lit gold at night.
  void _charminar(Canvas canvas, Offset foot) {
    final body = fillOf(
      night ? Color.lerp(storyLampLight, _stone, 0.35)! : _stone,
    );
    final shade = fillOf(
      night
          ? Color.lerp(storyLampLight, StoryInk.brick, 0.4)!
          : StoryInk.khakiShade,
    );
    final x = foot.dx, y = foot.dy;
    // The square body with its arch.
    canvas.drawRect(Rect.fromLTRB(x - 30, y - 52, x + 30, y), body);
    canvas.drawRect(Rect.fromLTRB(x - 30, y - 58, x + 30, y - 52), shade);
    final arch = Path()
      ..moveTo(x - 14, y)
      ..lineTo(x - 14, y - 26)
      ..quadraticBezierTo(x, y - 46, x + 14, y - 26)
      ..lineTo(x + 14, y)
      ..close();
    canvas.drawPath(arch, fillOf(night ? storyNightSky : StoryInk.skyline));
    // The gallery of small arches above.
    for (var i = 0; i < 5; i++) {
      canvas.drawRect(Rect.fromLTWH(x - 25 + i * 10.5, y - 50, 5, 6), shade);
    }
    // Minarets: tall, banded, each with a little onion dome.
    for (final mx in [x - 32, x + 32]) {
      canvas.drawRect(Rect.fromLTRB(mx - 4, y - 96, mx + 4, y), body);
      for (final band in [y - 58, y - 74, y - 88]) {
        canvas.drawRect(
          Rect.fromLTRB(mx - 6, band - 2, mx + 6, band + 1),
          shade,
        );
      }
      canvas.drawOval(Rect.fromLTRB(mx - 5, y - 106, mx + 5, y - 94), body);
      canvas.drawLine(
        Offset(mx, y - 106),
        Offset(mx, y - 111),
        strokeOf(shade.color, 1),
      );
    }
  }

  /// The founder in a frame, his son beside him, and the clock over the till.
  void _photosAndClock(Canvas canvas) {
    final frame = fillOf(_wood);
    for (final (x, y, w, h) in [
      (168.0, 52.0, 30.0, 38.0),
      (206.0, 58.0, 26.0, 32.0),
    ]) {
      canvas.drawRect(Rect.fromLTWH(x, y, w, h), frame);
      canvas.drawRect(
        Rect.fromLTWH(x + 3, y + 3, w - 6, h - 6),
        fillOf(Color.lerp(StoryInk.khaki, StoryInk.paper, 0.4)!),
      );
      // A head and shoulders in sepia.
      final cx = x + w / 2;
      canvas.drawCircle(
        Offset(cx, y + h * 0.42),
        w * 0.16,
        fillOf(StoryInk.khakiShade),
      );
      canvas.drawOval(
        Rect.fromLTRB(cx - w * 0.3, y + h * 0.62, cx + w * 0.3, y + h + 2),
        fillOf(StoryInk.khakiShade),
      );
      canvas.drawRect(Rect.fromLTWH(x, y + h, w, 3), frame);
    }
    // A garland over the founder's frame.
    for (var i = 0; i < 7; i++) {
      final a = i / 6 * math.pi;
      canvas.drawCircle(
        Offset(183 - math.cos(a) * 15, 52 + math.sin(a) * 8),
        1.8,
        fillOf(i.isEven ? StoryInk.marigold : StoryInk.paper),
      );
    }
    // The clock: a face, two hands, a pendulum box below.
    const c = Offset(290, 44);
    canvas.drawCircle(c, 15, frame);
    canvas.drawCircle(c, 12, fillOf(StoryInk.paper));
    for (var i = 0; i < 12; i++) {
      final a = i / 12 * math.pi * 2;
      canvas.drawCircle(
        c + Offset(math.cos(a), math.sin(a)) * 9.5,
        0.8,
        fillOf(StoryInk.ink),
      );
    }
    canvas.drawLine(c, c + const Offset(0, -8), strokeOf(StoryInk.ink, 1.4));
    canvas.drawLine(c, c + const Offset(6, 2), strokeOf(StoryInk.ink, 1.4));
    canvas.drawRect(const Rect.fromLTRB(284, 59, 296, 80), frame);
    canvas.drawCircle(const Offset(290, 74), 3, fillOf(_brass));
  }

  /// The glass counter of biscuits and the tea urn.
  void _counter(Canvas canvas) {
    // Counter body, wood, with a glass front.
    canvas.drawRect(const Rect.fromLTRB(236, 112, 384, 174), fillOf(_wood));
    canvas.drawRect(
      const Rect.fromLTRB(242, 118, 378, 150),
      fillOf(StoryInk.windshield.withValues(alpha: 0.55)),
    );
    canvas.drawRect(const Rect.fromLTRB(232, 108, 388, 113), fillOf(_marble));
    // Osmania biscuits in rows behind the glass.
    for (var row = 0; row < 2; row++) {
      for (var i = 0; i < 11; i++) {
        canvas.drawCircle(
          Offset(250 + i * 12.0 + row * 6, 128 + row * 12.0),
          4.4,
          fillOf(i.isEven ? StoryInk.marigold : StoryInk.marigoldShade),
        );
      }
    }
    // Tall jars on top, red lids.
    for (var i = 0; i < 3; i++) {
      final x = 244 + i * 22.0;
      canvas.drawRRect(
        RRect.fromLTRBR(x, 82, x + 16, 108, const Radius.circular(3)),
        fillOf(const Color(0xFFFFFFFF).withValues(alpha: 0.55)),
      );
      canvas.drawRect(
        Rect.fromLTRB(x + 1, 78, x + 15, 83),
        fillOf(StoryInk.brick),
      );
      for (var b = 0; b < 3; b++) {
        canvas.drawCircle(
          Offset(x + 8, 102 - b * 6.0),
          4,
          fillOf(StoryInk.khakiShade),
        );
      }
    }
    // The brass urn, with a tap and a little flame under it.
    canvas.drawRRect(
      RRect.fromLTRBR(334, 70, 364, 106, const Radius.circular(8)),
      fillOf(_brass),
    );
    canvas.drawOval(const Rect.fromLTRB(338, 62, 360, 74), fillOf(_brass));
    canvas.drawCircle(const Offset(349, 60), 3, fillOf(StoryInk.marigoldShade));
    canvas.drawRect(
      const Rect.fromLTRB(328, 92, 336, 95),
      fillOf(StoryInk.marigoldShade),
    );
    canvas.drawRect(
      const Rect.fromLTRB(338, 80, 360, 83),
      fillOf(StoryInk.paper.withValues(alpha: 0.35)),
    );
    // Small glasses of chai on a tray.
    for (var i = 0; i < 4; i++) {
      final x = 300 + i * 7.0;
      canvas.drawRect(
        Rect.fromLTRB(x, 99, x + 5, 108),
        fillOf(StoryInk.marigoldShade),
      );
    }
  }

  /// Two marble tables with bentwood chairs, one each side of the room.
  void _tables(Canvas canvas) {
    for (final cx in [36.0, 196.0]) {
      final chair = strokeOf(StoryInk.ink, 2.2);
      // Chair behind the table: a round back.
      canvas.drawArc(
        Rect.fromCenter(center: Offset(cx + 16, 174), width: 22, height: 26),
        math.pi,
        math.pi,
        false,
        chair,
      );
      canvas.drawLine(Offset(cx + 5, 174), Offset(cx + 5, 210), chair);
      canvas.drawLine(Offset(cx + 27, 174), Offset(cx + 27, 210), chair);
      // The table: a white marble top on a black iron leg.
      canvas.drawOval(
        Rect.fromCenter(center: Offset(cx, 186), width: 44, height: 9),
        fillOf(_marble),
      );
      canvas.drawRect(
        Rect.fromLTRB(cx - 2, 190, cx + 2, 220),
        fillOf(StoryInk.ink),
      );
      canvas.drawRect(
        Rect.fromLTRB(cx - 12, 218, cx + 12, 222),
        fillOf(StoryInk.ink),
      );
      // A saucer and a glass of chai on it.
      canvas.drawOval(
        Rect.fromCenter(center: Offset(cx - 6, 182), width: 12, height: 3),
        fillOf(StoryInk.paper),
      );
      canvas.drawRect(
        Rect.fromLTRB(cx - 9, 173, cx - 3, 182),
        fillOf(StoryInk.marigoldShade),
      );
    }
  }

  void _floor(Canvas canvas) {
    canvas.drawRect(
      const Rect.fromLTRB(0, ground, storyWorldWidth, storyWorldHeight),
      fillOf(StoryInk.paper),
    );
    final dark = fillOf(Color.lerp(StoryInk.ink, StoryInk.teal, 0.2)!);
    for (var row = 0; row < 3; row++) {
      final h = 8.0 + row * 3;
      final y = ground + [0.0, 8.0, 19.0][row];
      for (var i = 0; i < 26; i++) {
        if ((i + row).isOdd) continue;
        canvas.drawRect(Rect.fromLTWH(i * 16.0 - row * 4, y, 16, h), dark);
      }
    }
  }

  /// Bulbs on cords. At night they carry the room.
  void _lamps(Canvas canvas) {
    if (night) {
      // The room falls dark, and the bulbs light pools of it back up.
      canvas.drawRect(
        const Rect.fromLTWH(0, 0, storyWorldWidth, storyWorldHeight),
        fillOf(
          Color.lerp(StoryInk.ink, StoryInk.teal, 0.3)!.withValues(alpha: 0.3),
        ),
      );
      for (final x in [110.0, 300.0]) {
        canvas.drawCircle(
          Offset(x, 60),
          110,
          Paint()
            ..shader = Gradient.radial(Offset(x, 60), 110, [
              storyLampLight.withValues(alpha: 0.28),
              storyLampLight.withValues(alpha: 0),
            ]),
        );
      }
    }
    for (final x in [110.0, 300.0]) {
      canvas.drawLine(Offset(x, 0), Offset(x, 22), strokeOf(StoryInk.ink, 1));
      canvas.drawPath(
        Path()
          ..moveTo(x - 10, 30)
          ..lineTo(x - 4, 22)
          ..lineTo(x + 4, 22)
          ..lineTo(x + 10, 30)
          ..close(),
        fillOf(StoryInk.teal),
      );
      canvas.drawCircle(Offset(x, 31), 3, fillOf(storyLampLight));
    }
  }
}

/// The ceiling fan, turning in short spells.
class CafeFan extends IdleBit {
  CafeFan() : super(seconds: 3, chance: 0.9, position: Vector2(205, 12));

  double _angle = 0;

  @override
  void update(double dt) {
    super.update(dt);
    if (t > 0) _angle += dt * 9 * math.sin(t * math.pi).clamp(0.3, 1.0);
  }

  @override
  void render(Canvas canvas) {
    canvas.drawLine(
      const Offset(0, -12),
      Offset.zero,
      strokeOf(StoryInk.ink, 1.4),
    );
    final blade = fillOf(Color.lerp(StoryInk.paper, StoryInk.ink, 0.35)!);
    for (var i = 0; i < 3; i++) {
      final a = _angle + i * math.pi * 2 / 3;
      // Seen from below and a little in front: blades sweep a flat ellipse.
      final tip = Offset(math.cos(a) * 30, math.sin(a) * 4);
      canvas.drawLine(Offset.zero, tip, strokeOf(blade.color, 3.4));
    }
    canvas.drawCircle(Offset.zero, 4, fillOf(StoryInk.ink));
  }
}
