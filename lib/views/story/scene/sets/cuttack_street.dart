import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:words625/views/story/scene/engine/idle_bit.dart';
import 'package:words625/views/story/scene/engine/paint_kit.dart';
import 'package:words625/views/story/scene/engine/story_palette.dart';

/// Which Odisha street.
enum OdiaStreet {
  /// `bg.dahibara_cart`: Hari Bhaina's cart at the mouth of the Saheed
  /// Nagar lane. A great aluminium pot of dahibara, a bucket of aloo dum,
  /// sal-leaf bowls, a striped umbrella.
  dahibara,

  /// `bg.cuttack_street`: an old Cuttack lane. Balconies, wires, a cycle
  /// rickshaw, and a shop window full of silver filigree.
  lane,

  /// `bg.fish_market`: Jobra at five in the morning. A tin roof, bulbs,
  /// fish on slabs and baskets, a wet floor.
  fishMarket,

  /// `bg.cuttack_pandal`: Dussehra night. A pandal faced in silver lace,
  /// a halo of gold where the goddess stands, lights strung everywhere.
  pandal,
}

/// The streets of Sourav's Odisha.
class OdiaStreetBackdrop extends PositionComponent {
  OdiaStreetBackdrop(this.kind) : super(priority: -10);

  final OdiaStreet kind;

  static const double ground = 222;

  late final Picture _picture = recordPicture(_paint);

  @override
  void render(Canvas canvas) => canvas.drawPicture(_picture);

  static final _lime = Color.lerp(StoryInk.paper, StoryInk.marigold, 0.28)!;
  static final _limeShade = Color.lerp(_lime, StoryInk.ink, 0.14)!;
  static final _blueWash = Color.lerp(StoryInk.paper, StoryInk.teal, 0.3)!;
  static final _aluminium = Color.lerp(StoryInk.paper, StoryInk.ink, 0.25)!;
  static final _silver = Color.lerp(StoryInk.paper, StoryInk.skyline, 0.6)!;

  void _paint(Canvas canvas) {
    switch (kind) {
      case OdiaStreet.dahibara:
        _sky(canvas, [
          StoryInk.skylineWindow,
          Color.lerp(StoryInk.paper, StoryInk.marigold, 0.2)!,
        ]);
        _houses(canvas, night: false);
        _street(canvas);
        _cart(canvas);
      case OdiaStreet.lane:
        _sky(canvas, [StoryInk.skylineWindow, StoryInk.paper]);
        _houses(canvas, night: false);
        _filigreeShop(canvas);
        _street(canvas);
        _rickshaw(canvas);
      case OdiaStreet.fishMarket:
        _fishMarket(canvas);
      case OdiaStreet.pandal:
        _sky(canvas, [
          storyNightSky,
          Color.lerp(storyNightSky, StoryInk.brick, 0.25)!,
        ]);
        _houses(canvas, night: true);
        _pandal(canvas);
        _street(canvas);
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

  /// Two-storey houses in lime and blue wash, with balconies and wires.
  void _houses(Canvas canvas, {required bool night}) {
    Color tone(Color c) => night ? Color.lerp(c, storyNightSky, 0.65)! : c;
    for (final (x, w, h, wall) in [
      (0.0, 96.0, 150.0, _lime),
      (94.0, 80.0, 128.0, _blueWash),
      (284.0, 70.0, 140.0, _blueWash),
      (352.0, 60.0, 160.0, _lime),
    ]) {
      canvas.drawRect(Rect.fromLTWH(x, ground - h, w, h), fillOf(tone(wall)));
      canvas.drawRect(
        Rect.fromLTWH(x - 2, ground - h, w + 4, 5),
        fillOf(tone(_limeShade)),
      );
      // Upstairs: green shutters and a little balcony rail.
      for (var i = 0; i < (w / 34).floor(); i++) {
        final wx = x + 10 + i * 34;
        canvas.drawRect(
          Rect.fromLTWH(wx, ground - h + 18, 18, 24),
          fillOf(
            night
                ? storyLampLight.withValues(alpha: 0.55)
                : tone(StoryInk.leafShade),
          ),
        );
      }
      final rail = strokeOf(tone(StoryInk.ink), 1);
      canvas.drawLine(
        Offset(x + 4, ground - h + 50),
        Offset(x + w - 4, ground - h + 50),
        rail,
      );
      for (var bx = x + 6; bx < x + w - 4; bx += 6) {
        canvas.drawLine(
          Offset(bx, ground - h + 50),
          Offset(bx, ground - h + 58),
          rail,
        );
      }
    }
    // Electric wires sagging across the lane.
    final wire = strokeOf(
      (night ? StoryInk.paper : StoryInk.ink).withValues(alpha: 0.4),
      0.8,
    );
    for (final y in [40.0, 48.0]) {
      canvas.drawPath(
        Path()
          ..moveTo(0, y)
          ..quadraticBezierTo(200, y + 22, 400, y - 4),
        wire,
      );
    }
  }

  void _street(Canvas canvas) {
    canvas.drawRect(
      const Rect.fromLTRB(0, ground, storyWorldWidth, storyWorldHeight),
      fillOf(StoryInk.footpath),
    );
    canvas.drawRect(
      const Rect.fromLTRB(0, ground, storyWorldWidth, ground + 3),
      fillOf(StoryInk.shutter),
    );
  }

  /// Hari Bhaina's cart.
  void _cart(Canvas canvas) {
    // The umbrella: red and white panels.
    final c = const Offset(250, 70);
    for (var i = 0; i < 6; i++) {
      final a0 = math.pi + i * math.pi / 6;
      canvas.drawPath(
        Path()
          ..moveTo(c.dx, c.dy)
          ..arcTo(
            Rect.fromCenter(center: c, width: 170, height: 70),
            a0,
            math.pi / 6,
            false,
          )
          ..close(),
        fillOf(i.isEven ? StoryInk.brick : StoryInk.paper),
      );
    }
    canvas.drawLine(c, Offset(c.dx, 160), strokeOf(StoryInk.ink, 2));
    // The cart body on cycle wheels.
    canvas.drawRect(
      const Rect.fromLTRB(176, 150, 324, 192),
      fillOf(StoryInk.leaf),
    );
    canvas.drawRect(
      const Rect.fromLTRB(170, 145, 330, 151),
      fillOf(StoryInk.paper),
    );
    canvas.drawRect(
      const Rect.fromLTRB(176, 168, 324, 172),
      fillOf(StoryInk.marigold),
    );
    for (final x in [196.0, 304.0]) {
      canvas.drawCircle(Offset(x, 204), 14, strokeOf(StoryInk.ink, 2.4));
      canvas.drawCircle(Offset(x, 204), 2, fillOf(StoryInk.ink));
    }
    // The big pot of dahibara, a bucket of aloo dum, a stack of leaf bowls.
    canvas.drawPath(
      Path()
        ..moveTo(188, 145)
        ..quadraticBezierTo(182, 112, 212, 108)
        ..lineTo(232, 108)
        ..quadraticBezierTo(262, 112, 256, 145)
        ..close(),
      fillOf(_aluminium),
    );
    canvas.drawOval(
      const Rect.fromLTRB(206, 104, 238, 112),
      fillOf(StoryInk.paper),
    );
    canvas.drawRect(
      const Rect.fromLTRB(268, 122, 298, 145),
      fillOf(StoryInk.brickShade),
    );
    canvas.drawOval(
      const Rect.fromLTRB(268, 118, 298, 126),
      fillOf(StoryInk.marigoldShade),
    );
    for (var i = 0; i < 6; i++) {
      canvas.drawOval(
        Rect.fromLTWH(304, 140 - i * 2.4, 18, 5),
        fillOf(i.isEven ? StoryInk.leaf : StoryInk.leafShade),
      );
    }
    // Sev in a jar, onions in a tray.
    canvas.drawRect(
      const Rect.fromLTRB(180, 128, 186, 145),
      fillOf(StoryInk.marigold),
    );
    for (var i = 0; i < 4; i++) {
      canvas.drawCircle(
        Offset(264 + i * 6.0, 143),
        2.2,
        fillOf(Color.lerp(StoryInk.brick, StoryInk.paper, 0.5)!),
      );
    }
  }

  /// A filigree shop: a dark window with silver lacework glinting in it.
  void _filigreeShop(Canvas canvas) {
    canvas.drawRect(
      const Rect.fromLTRB(174, 104, 286, ground),
      fillOf(StoryInk.brickShade),
    );
    canvas.drawRect(
      const Rect.fromLTRB(170, 98, 290, 106),
      fillOf(StoryInk.marigoldShade),
    );
    canvas.drawRect(
      const Rect.fromLTRB(184, 114, 276, 176),
      fillOf(StoryInk.interior),
    );
    final silver = strokeOf(_silver, 1.2);
    // A peacock, a flower and a little temple, in silver wire.
    for (final (x, y, r) in [
      (206.0, 140.0, 12.0),
      (236.0, 136.0, 10.0),
      (262.0, 146.0, 9.0),
    ]) {
      canvas.drawCircle(Offset(x, y), r, silver);
      for (var i = 0; i < 8; i++) {
        final a = i * math.pi / 4;
        canvas.drawCircle(
          Offset(x + math.cos(a) * r * 0.6, y + math.sin(a) * r * 0.6),
          r * 0.25,
          silver,
        );
      }
    }
    canvas.drawRect(
      const Rect.fromLTRB(184, 160, 276, 164),
      fillOf(_silver.withValues(alpha: 0.4)),
    );
    canvas.drawRect(
      const Rect.fromLTRB(180, 182, 280, ground),
      fillOf(StoryInk.shutter),
    );
  }

  void _rickshaw(Canvas canvas) {
    final frame = strokeOf(StoryInk.ink, 2);
    canvas.drawCircle(const Offset(330, 206), 14, frame);
    canvas.drawCircle(const Offset(374, 206), 14, frame);
    canvas.drawPath(
      Path()
        ..moveTo(318, 190)
        ..lineTo(320, 150)
        ..quadraticBezierTo(352, 132, 386, 150)
        ..lineTo(388, 190)
        ..close(),
      fillOf(StoryInk.teal),
    );
    canvas.drawRect(
      const Rect.fromLTRB(326, 176, 382, 186),
      fillOf(StoryInk.brick),
    );
  }

  void _fishMarket(Canvas canvas) {
    // Dark before dawn, under a tin roof.
    canvas.drawRect(
      const Rect.fromLTWH(0, 0, storyWorldWidth, storyWorldHeight),
      fillOf(Color.lerp(storyNightSky, StoryInk.teal, 0.35)!),
    );
    canvas.drawRect(
      const Rect.fromLTRB(0, 0, storyWorldWidth, 30),
      fillOf(_aluminium),
    );
    for (var x = 0.0; x < storyWorldWidth; x += 10) {
      canvas.drawLine(
        Offset(x, 0),
        Offset(x, 30),
        strokeOf(StoryInk.shutter, 1),
      );
    }
    for (final x in [30.0, 200.0, 370.0]) {
      canvas.drawRect(
        Rect.fromLTRB(x - 3, 30, x + 3, ground),
        fillOf(StoryInk.ink),
      );
      // A bulb on a wire.
      canvas.drawLine(
        Offset(x + 40, 30),
        Offset(x + 40, 52),
        strokeOf(StoryInk.ink, 1),
      );
      canvas.drawCircle(
        Offset(x + 40, 56),
        70,
        Paint()
          ..shader = Gradient.radial(Offset(x + 40, 56), 70, [
            storyLampLight.withValues(alpha: 0.3),
            storyLampLight.withValues(alpha: 0),
          ]),
      );
      canvas.drawCircle(Offset(x + 40, 56), 4, fillOf(storyLampLight));
    }
    // Stalls: a concrete slab each, fish laid out, baskets below.
    for (final x in [40.0, 228.0]) {
      canvas.drawRect(
        Rect.fromLTRB(x, 146, x + 132, 158),
        fillOf(StoryInk.footpath),
      );
      canvas.drawRect(
        Rect.fromLTRB(x + 6, 158, x + 126, 196),
        fillOf(StoryInk.shutter),
      );
      for (var i = 0; i < 7; i++) {
        _fish(
          canvas,
          Offset(x + 14 + i * 17.0, 142 - (i % 2) * 5),
          i.isEven ? 1 : -1,
        );
      }
      // A heap of ice, a hand scale.
      canvas.drawCircle(
        Offset(x + 112, 140),
        8,
        fillOf(StoryInk.paper.withValues(alpha: 0.7)),
      );
      canvas.drawLine(
        Offset(x + 66, 100),
        Offset(x + 66, 116),
        strokeOf(StoryInk.ink, 1),
      );
      canvas.drawLine(
        Offset(x + 52, 116),
        Offset(x + 80, 116),
        strokeOf(StoryInk.ink, 1.4),
      );
      canvas.drawArc(
        Rect.fromLTWH(x + 46, 116, 12, 8),
        0,
        math.pi,
        true,
        fillOf(_aluminium),
      );
      canvas.drawArc(
        Rect.fromLTWH(x + 74, 116, 12, 8),
        0,
        math.pi,
        true,
        fillOf(_aluminium),
      );
    }
    for (final x in [18.0, 196.0, 380.0]) {
      canvas.drawOval(
        Rect.fromLTWH(x - 14, 196, 28, 22),
        fillOf(StoryInk.khakiShade),
      );
      canvas.drawOval(
        Rect.fromLTWH(x - 14, 194, 28, 8),
        fillOf(StoryInk.khaki),
      );
    }
    // The wet floor, with the bulbs in it.
    canvas.drawRect(
      const Rect.fromLTRB(0, ground, storyWorldWidth, storyWorldHeight),
      fillOf(Color.lerp(StoryInk.road, StoryInk.teal, 0.25)!),
    );
    for (final x in [70.0, 240.0]) {
      canvas.drawOval(
        Rect.fromCenter(center: Offset(x, 240), width: 40, height: 5),
        fillOf(storyLampLight.withValues(alpha: 0.25)),
      );
    }
  }

  /// A silver fish: rohu, ilish, pomfret alike, from this far off.
  static void _fish(Canvas canvas, Offset at, double dir) {
    final body = fillOf(Color.lerp(StoryInk.paper, StoryInk.skyline, 0.5)!);
    canvas.drawOval(Rect.fromCenter(center: at, width: 15, height: 6), body);
    canvas.drawPath(
      Path()
        ..moveTo(at.dx + 7 * dir, at.dy)
        ..lineTo(at.dx + 11 * dir, at.dy - 3)
        ..lineTo(at.dx + 11 * dir, at.dy + 3)
        ..close(),
      body,
    );
    canvas.drawCircle(
      at.translate(-4.5 * dir, -0.8),
      0.9,
      fillOf(StoryInk.ink),
    );
  }

  /// The pandal: a towering arch of silver lace (the chandi medha), a gold
  /// halo at its heart where Maa Durga stands, bulbs along every edge.
  void _pandal(Canvas canvas) {
    final silver = fillOf(_silver);
    // The tall facade, with a pointed crown.
    final facade = Path()
      ..moveTo(110, ground)
      ..lineTo(110, 70)
      ..quadraticBezierTo(200, -4, 290, 70)
      ..lineTo(290, ground)
      ..close();
    canvas.drawPath(
      facade,
      fillOf(Color.lerp(StoryInk.brick, StoryInk.ink, 0.3)!),
    );
    // Silver lace: rings of little circles over the face of it.
    final lace = strokeOf(_silver, 1);
    canvas.save();
    canvas.clipPath(facade);
    for (var y = 20.0; y < ground; y += 14) {
      for (var x = 112.0 + ((y ~/ 14).isOdd ? 7 : 0); x < 290; x += 14) {
        canvas.drawCircle(Offset(x, y), 5, lace);
      }
    }
    canvas.restore();
    // The halo, gold, and the arch where the goddess stands.
    canvas.drawCircle(
      const Offset(200, 112),
      54,
      Paint()
        ..shader = Gradient.radial(const Offset(200, 112), 54, [
          storyLampLight,
          StoryInk.marigold.withValues(alpha: 0.3),
        ]),
    );
    canvas.drawCircle(const Offset(200, 112), 54, strokeOf(_silver, 3));
    for (var i = 0; i < 16; i++) {
      final a = i * math.pi / 8;
      canvas.drawCircle(
        const Offset(200, 112) + Offset(math.cos(a), math.sin(a)) * 54,
        3.4,
        silver,
      );
    }
    canvas.drawPath(
      Path()
        ..moveTo(150, ground)
        ..lineTo(150, 150)
        ..quadraticBezierTo(200, 118, 250, 150)
        ..lineTo(250, ground)
        ..close(),
      fillOf(Color.lerp(StoryInk.brick, StoryInk.marigold, 0.2)!),
    );
    canvas.drawPath(
      Path()
        ..moveTo(150, ground)
        ..lineTo(150, 150)
        ..quadraticBezierTo(200, 118, 250, 150)
        ..lineTo(250, ground),
      strokeOf(_silver, 3),
    );
    // Bulbs along the crown and down both sides.
    for (var i = 0; i <= 24; i++) {
      final t = i / 24;
      final x = 110 + 180 * t;
      final y = (1 - t) * (1 - t) * 70 + 2 * (1 - t) * t * -4 + t * t * 70;
      canvas.drawCircle(
        Offset(x, y),
        2,
        fillOf(i.isEven ? storyLampLight : StoryInk.brick),
      );
    }
    for (var y = 76.0; y < ground; y += 12) {
      canvas.drawCircle(Offset(110, y), 2, fillOf(storyLampLight));
      canvas.drawCircle(Offset(290, y), 2, fillOf(storyLampLight));
    }
  }
}

/// Bulbs strung along the pandal's lanes, chasing each other now and then.
class ChasingBulbs extends IdleBit {
  ChasingBulbs()
    : super(seconds: 2.4, chance: 0.9, position: Vector2.zero(), priority: -6);

  @override
  void render(Canvas canvas) {
    const count = 30;
    final lead = (t * count * 2).floor();
    for (var i = 0; i < count; i++) {
      final x = 6 + i * 13.3;
      final y = 18 + math.sin(i / count * math.pi) * 18;
      final lit = t > 0 && (lead - i) % 6 < 2;
      canvas.drawCircle(
        Offset(x, y),
        lit ? 2.8 : 2,
        fillOf(
          lit
              ? storyFlameCore
              : [storyLampLight, StoryInk.brick, StoryInk.leaf][i % 3],
        ),
      );
    }
  }
}
