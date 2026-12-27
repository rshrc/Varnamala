import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:words625/views/story/scene/engine/idle_bit.dart';
import 'package:words625/views/story/scene/engine/paint_kit.dart';
import 'package:words625/views/story/scene/engine/story_palette.dart';

/// Which part of Puri at Rath Yatra.
enum PuriScene {
  /// `bg.puri_crowd`: the Grand Road. A sea of people, and the three
  /// chariots in their colours: Jagannath's red and yellow, Balabhadra's
  /// red and green, Subhadra's red and black.
  grandRoad,

  /// `bg.rath_khala`: the chariot yard. Logs, wheels taller than a man,
  /// a half-built chariot in its scaffold, sawdust.
  rathKhala,

  /// `bg.puri_beach`: the beach at night, the waves coming in white, the
  /// temple's tower dark against the moon.
  beach,
}

/// Puri, for Rath Yatra.
class PuriBackdrop extends PositionComponent {
  PuriBackdrop(this.scene) : super(priority: -10);

  final PuriScene scene;

  static const double ground = 224;

  late final Picture _picture = recordPicture(_paint);

  @override
  void render(Canvas canvas) => canvas.drawPicture(_picture);

  static final _timber = Color.lerp(StoryInk.khaki, StoryInk.brickShade, 0.35)!;
  static final _timberShade = Color.lerp(_timber, StoryInk.ink, 0.3)!;
  static final _sand = Color.lerp(StoryInk.khaki, StoryInk.paper, 0.35)!;

  void _paint(Canvas canvas) {
    switch (scene) {
      case PuriScene.grandRoad:
        _sky(canvas, [
          Color.lerp(StoryInk.skyline, StoryInk.teal, 0.2)!,
          storyDawnGold,
        ]);
        _templeTower(canvas, const Offset(200, 120), 0.7, StoryInk.khakiShade);
        _chariot(canvas, 70, 1.0, StoryInk.leaf);
        _chariot(canvas, 330, 0.95, StoryInk.ink);
        _chariot(canvas, 200, 1.15, StoryInk.marigold);
        _road(canvas, StoryInk.khaki);
        _crowd(canvas);
      case PuriScene.rathKhala:
        _sky(canvas, [StoryInk.skylineWindow, StoryInk.paper]);
        _templeTower(canvas, const Offset(340, 150), 0.55, StoryInk.skyline);
        _yard(canvas);
      case PuriScene.beach:
        _sky(canvas, [
          storyNightSky,
          Color.lerp(storyNightSky, StoryInk.teal, 0.35)!,
        ]);
        canvas.drawCircle(const Offset(300, 46), 16, fillOf(StoryInk.paper));
        canvas.drawCircle(
          const Offset(300, 46),
          34,
          fillOf(StoryInk.paper.withValues(alpha: 0.08)),
        );
        _templeTower(
          canvas,
          const Offset(60, 150),
          0.6,
          Color.lerp(storyNightSky, StoryInk.ink, 0.5)!,
        );
        _sea(canvas);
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

  /// The Jagannath temple's curved tower, the wheel on top and its flag.
  void _templeTower(Canvas canvas, Offset foot, double scale, Color color) {
    canvas.save();
    canvas.translate(foot.dx, foot.dy);
    canvas.scale(scale);
    final body = fillOf(color);
    canvas.drawPath(
      Path()
        ..moveTo(-40, 0)
        ..cubicTo(-40, -80, -22, -130, 0, -140)
        ..cubicTo(22, -130, 40, -80, 40, 0)
        ..close(),
      body,
    );
    final rib = strokeOf(Color.lerp(color, StoryInk.ink, 0.2)!, 1.6);
    for (var i = 1; i < 7; i++) {
      final y = -i * 18.0;
      final half = 40 - i * i * 0.85;
      canvas.drawLine(Offset(-half, y), Offset(half, y), rib);
    }
    canvas.drawOval(const Rect.fromLTRB(-12, -150, 12, -138), body);
    canvas.drawCircle(const Offset(0, -158), 6, strokeOf(color, 2));
    canvas.drawLine(
      const Offset(0, -164),
      const Offset(0, -180),
      strokeOf(StoryInk.ink, 1.4),
    );
    canvas.drawPath(
      Path()
        ..moveTo(0, -180)
        ..lineTo(22, -175)
        ..lineTo(0, -170)
        ..close(),
      fillOf(StoryInk.brick),
    );
    canvas.restore();
  }

  /// A chariot: a wooden deck on big wheels, a tall tiered canopy striped in
  /// red and the deity's colour, a flag on top.
  void _chariot(Canvas canvas, double x, double scale, Color colour) {
    canvas.save();
    canvas.translate(x, 196);
    canvas.scale(scale);
    final red = fillOf(StoryInk.brick);
    final other = fillOf(colour);
    // The canopy: a cone of stripes.
    final cone = Path()
      ..moveTo(-38, -60)
      ..quadraticBezierTo(-26, -150, 0, -176)
      ..quadraticBezierTo(26, -150, 38, -60)
      ..close();
    canvas.save();
    canvas.clipPath(cone);
    for (var i = 0; i < 12; i++) {
      canvas.drawRect(
        Rect.fromLTWH(-40, -180 + i * 10.0, 80, 10),
        i.isEven ? red : other,
      );
    }
    canvas.restore();
    canvas.drawCircle(const Offset(0, -178), 4, fillOf(storyLampLight));
    canvas.drawLine(
      const Offset(0, -180),
      const Offset(0, -196),
      strokeOf(StoryInk.ink, 1.2),
    );
    canvas.drawPath(
      Path()
        ..moveTo(0, -196)
        ..lineTo(14, -192)
        ..lineTo(0, -188)
        ..close(),
      other,
    );
    // The deck, painted wood, horses on the front.
    canvas.drawRect(const Rect.fromLTRB(-44, -60, 44, -20), fillOf(_timber));
    canvas.drawRect(const Rect.fromLTRB(-44, -40, 44, -34), other);
    for (final hx in [-26.0, 0.0, 26.0]) {
      canvas.drawOval(
        Rect.fromCenter(center: Offset(hx, -46), width: 12, height: 10),
        fillOf(StoryInk.paper),
      );
    }
    // Wheels.
    for (final wx in [-34.0, -12.0, 12.0, 34.0]) {
      canvas.drawCircle(Offset(wx, -10), 12, fillOf(_timberShade));
      canvas.drawCircle(Offset(wx, -10), 12, strokeOf(StoryInk.ink, 1.2));
      for (var s = 0; s < 4; s++) {
        final a = s * math.pi / 4;
        canvas.drawLine(
          Offset(wx + math.cos(a) * 11, -10 + math.sin(a) * 11),
          Offset(wx - math.cos(a) * 11, -10 - math.sin(a) * 11),
          strokeOf(StoryInk.ink, 0.8),
        );
      }
    }
    canvas.restore();
  }

  void _road(Canvas canvas, Color color) {
    canvas.drawRect(
      const Rect.fromLTRB(0, 196, storyWorldWidth, storyWorldHeight),
      fillOf(color),
    );
  }

  /// Heads, hundreds of them, between the chariots and us.
  void _crowd(Canvas canvas) {
    final random = math.Random(4);
    final shirts = [
      StoryInk.brick,
      StoryInk.marigold,
      StoryInk.paper,
      StoryInk.teal,
      StoryInk.leaf,
    ];
    for (var row = 0; row < 3; row++) {
      for (var i = 0; i < 44; i++) {
        final x = i * 9.4 + random.nextDouble() * 5 - (row * 4);
        final y = 188.0 + row * 9 + random.nextDouble() * 3;
        canvas.drawRect(
          Rect.fromLTWH(x - 3.5, y, 7, 12),
          fillOf(shirts[(i + row * 2) % shirts.length]),
        );
        canvas.drawCircle(
          Offset(x, y - 2),
          3.2,
          fillOf(i.isEven ? StoryInk.skinDeep : StoryInk.skinWarm),
        );
        canvas.drawArc(
          Rect.fromCircle(center: Offset(x, y - 3), radius: 3.2),
          math.pi,
          math.pi,
          true,
          fillOf(StoryInk.ink),
        );
      }
    }
    // The great ropes, stretched toward the chariots over the crowd.
    for (final (x0, x1) in [(0.0, 150.0), (400.0, 256.0)]) {
      canvas.drawLine(
        Offset(x0, 186),
        Offset(x1, 178),
        strokeOf(_timberShade, 3),
      );
    }
  }

  /// The chariot yard.
  void _yard(Canvas canvas) {
    canvas.drawRect(
      const Rect.fromLTRB(0, 190, storyWorldWidth, storyWorldHeight),
      fillOf(Color.lerp(_sand, _timber, 0.3)!),
    );
    // A shed roof of palm thatch on bamboo, to the left.
    canvas.drawPath(
      Path()
        ..moveTo(0, 60)
        ..lineTo(150, 44)
        ..lineTo(160, 66)
        ..lineTo(0, 84)
        ..close(),
      fillOf(StoryInk.khakiShade),
    );
    for (final x in [20.0, 140.0]) {
      canvas.drawLine(Offset(x, 70), Offset(x, 200), strokeOf(_timberShade, 3));
    }
    // A half-built chariot: the frame, with scaffold poles lashed round it.
    canvas.drawRect(const Rect.fromLTRB(186, 96, 300, 170), fillOf(_timber));
    for (var x = 194.0; x < 300; x += 16) {
      canvas.drawLine(
        Offset(x, 96),
        Offset(x, 170),
        strokeOf(_timberShade, 1.4),
      );
    }
    for (var y = 104.0; y < 170; y += 18) {
      canvas.drawLine(
        Offset(186, y),
        Offset(300, y),
        strokeOf(_timberShade, 1.4),
      );
    }
    final pole = strokeOf(Color.lerp(StoryInk.khaki, StoryInk.leaf, 0.3)!, 2.2);
    for (final x in [178.0, 244.0, 308.0]) {
      canvas.drawLine(Offset(x, 40), Offset(x, 200), pole);
    }
    canvas.drawLine(const Offset(170, 70), const Offset(316, 70), pole);
    canvas.drawLine(const Offset(170, 120), const Offset(316, 120), pole);
    // Two great wheels, waiting, taller than the people beside them.
    for (final x in [70.0, 340.0]) {
      final c = Offset(x, 168);
      canvas.drawCircle(c, 36, strokeOf(_timberShade, 7));
      for (var s = 0; s < 8; s++) {
        final a = s * math.pi / 8;
        canvas.drawLine(
          c + Offset(math.cos(a), math.sin(a)) * 34,
          c - Offset(math.cos(a), math.sin(a)) * 34,
          strokeOf(_timber, 3),
        );
      }
      canvas.drawCircle(c, 7, fillOf(_timberShade));
    }
    // Logs stacked on the ground, and curls of sawdust.
    for (var i = 0; i < 3; i++) {
      final y = 212 - i * 10.0;
      canvas.drawRRect(
        RRect.fromLTRBR(
          120 + i * 8.0,
          y,
          260 - i * 8.0,
          y + 10,
          const Radius.circular(5),
        ),
        fillOf(i.isEven ? _timber : _timberShade),
      );
      canvas.drawCircle(Offset(120 + i * 8.0 + 5, y + 5), 4, fillOf(_sand));
    }
    for (var i = 0; i < 14; i++) {
      canvas.drawCircle(
        Offset(20 + i * 27.0, 236 + (i % 3) * 5),
        1.6,
        fillOf(_sand),
      );
    }
  }

  void _sea(Canvas canvas) {
    final water = Color.lerp(storyNightSky, StoryInk.teal, 0.5)!;
    canvas.drawRect(
      const Rect.fromLTRB(0, 130, storyWorldWidth, 190),
      fillOf(water),
    );
    // The moon's path on the water.
    for (var i = 0; i < 8; i++) {
      canvas.drawLine(
        Offset(300 - 10 + i * 2.0, 136 + i * 7.0),
        Offset(300 + 10 - i * 1.0 + i * 3, 136 + i * 7.0),
        strokeOf(StoryInk.paper.withValues(alpha: 0.5 - i * 0.05), 1.4),
      );
    }
    canvas.drawRect(
      const Rect.fromLTRB(0, 190, storyWorldWidth, storyWorldHeight),
      fillOf(Color.lerp(_sand, storyNightSky, 0.45)!),
    );
    // A fishing boat drawn up on the sand.
    canvas.drawPath(
      Path()
        ..moveTo(300, 206)
        ..quadraticBezierTo(340, 222, 390, 204)
        ..lineTo(384, 196)
        ..lineTo(306, 198)
        ..close(),
      fillOf(Color.lerp(_timberShade, storyNightSky, 0.3)!),
    );
  }
}

/// Waves running up the sand and back.
class Surf extends IdleBit {
  Surf()
    : super(seconds: 3.2, chance: 1, position: Vector2.zero(), priority: -6);

  @override
  void render(Canvas canvas) {
    final reach = math.sin(t * math.pi);
    final foam = fillOf(StoryInk.paper.withValues(alpha: 0.7));
    final y = 188 + reach * 10;
    final path = Path()..moveTo(0, y);
    for (var x = 0.0; x <= storyWorldWidth; x += 25) {
      path.quadraticBezierTo(x + 12, y + 4, x + 25, y);
    }
    path
      ..lineTo(storyWorldWidth, y - 4)
      ..lineTo(0, y - 4)
      ..close();
    canvas.drawPath(path, foam);
    canvas.drawLine(
      const Offset(0, 160),
      const Offset(storyWorldWidth, 160),
      strokeOf(StoryInk.paper.withValues(alpha: 0.25 + 0.2 * reach), 1),
    );
  }
}
