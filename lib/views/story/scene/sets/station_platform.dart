import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:words625/views/story/scene/engine/paint_kit.dart';
import 'package:words625/views/story/scene/engine/story_palette.dart';

/// Whose station.
enum PlatformCity {
  /// `bg.bbsr_station`: Bhubaneswar, whose station front is crowned with a
  /// temple tower in the Kalinga style.
  bhubaneswar,

  /// `bg.secunderabad_station`: Secunderabad, domes and arches from the
  /// Nizam's railway, in the July rain.
  secunderabad,
}

/// A platform: the station's face across the tracks, a train in, the
/// canopy overhead, a yellow board, a tea trolley.
class PlatformBackdrop extends PositionComponent {
  PlatformBackdrop(this.city) : super(priority: -10);

  final PlatformCity city;

  static const double ground = 224;

  late final Picture _picture = recordPicture(_paint);

  @override
  void render(Canvas canvas) => canvas.drawPicture(_picture);

  static final _sandstone = Color.lerp(StoryInk.khaki, StoryInk.brick, 0.25)!;
  static final _sandShade = Color.lerp(_sandstone, StoryInk.ink, 0.22)!;
  static final _coach = Color.lerp(StoryInk.teal, StoryInk.ink, 0.2)!;

  void _paint(Canvas canvas) {
    final rainy = city == PlatformCity.secunderabad;
    canvas.drawRect(
      const Rect.fromLTWH(0, 0, storyWorldWidth, ground),
      fillOf(
        rainy
            ? Color.lerp(StoryInk.skyline, StoryInk.ink, 0.25)!
            : StoryInk.skylineWindow,
      ),
    );
    switch (city) {
      case PlatformCity.bhubaneswar:
        _templeFront(canvas);
      case PlatformCity.secunderabad:
        _nizamFront(canvas);
    }
    _train(canvas);
    _canopy(canvas);
    _platform(canvas);
    _board(canvas);
    _trolley(canvas);
  }

  /// A curved temple tower over the entrance, ribbed, with its round
  /// amalaka stone and a flag.
  void _templeFront(Canvas canvas) {
    canvas.drawRect(const Rect.fromLTRB(40, 96, 360, 150), fillOf(_sandstone));
    for (var x = 52.0; x < 352; x += 24) {
      canvas.drawRect(Rect.fromLTWH(x, 108, 10, 30), fillOf(_sandShade));
    }
    final tower = Path()
      ..moveTo(164, 96)
      ..cubicTo(164, 50, 180, 26, 200, 20)
      ..cubicTo(220, 26, 236, 50, 236, 96)
      ..close();
    canvas.drawPath(tower, fillOf(_sandstone));
    for (var i = 1; i < 6; i++) {
      final y = 96.0 - i * 13;
      final half = 36 - i * i * 0.9;
      canvas.drawLine(
        Offset(200 - half, y),
        Offset(200 + half, y),
        strokeOf(_sandShade, 2),
      );
    }
    canvas.drawLine(
      const Offset(200, 22),
      const Offset(200, 94),
      strokeOf(_sandShade, 2),
    );
    canvas.drawOval(const Rect.fromLTRB(188, 12, 212, 22), fillOf(_sandShade));
    canvas.drawLine(
      const Offset(200, 12),
      const Offset(200, 0),
      strokeOf(StoryInk.ink, 1.2),
    );
    canvas.drawPath(
      Path()
        ..moveTo(200, 0)
        ..lineTo(216, 4)
        ..lineTo(200, 8)
        ..close(),
      fillOf(StoryInk.brick),
    );
  }

  /// Cream walls, red trim, a row of arches and three white domes.
  void _nizamFront(Canvas canvas) {
    final cream = fillOf(Color.lerp(StoryInk.paper, StoryInk.marigold, 0.18)!);
    final red = fillOf(StoryInk.brick);
    canvas.drawRect(const Rect.fromLTRB(30, 84, 370, 150), cream);
    canvas.drawRect(const Rect.fromLTRB(30, 84, 370, 90), red);
    for (var x = 44.0; x < 360; x += 28) {
      canvas.drawPath(
        Path()
          ..moveTo(x, 146)
          ..lineTo(x, 112)
          ..quadraticBezierTo(x + 9, 98, x + 18, 112)
          ..lineTo(x + 18, 146)
          ..close(),
        fillOf(StoryInk.brickShade),
      );
    }
    for (final (x, r) in [(110.0, 14.0), (200.0, 22.0), (290.0, 14.0)]) {
      canvas.drawRect(Rect.fromLTRB(x - r, 84 - r * 0.6, x + r, 84), cream);
      canvas.drawArc(
        Rect.fromCircle(center: Offset(x, 84 - r * 0.6), radius: r),
        math.pi,
        math.pi,
        true,
        fillOf(StoryInk.paper),
      );
      canvas.drawLine(
        Offset(x, 84 - r * 1.6),
        Offset(x, 84 - r * 1.6 - 8),
        strokeOf(StoryInk.marigoldShade, 1.6),
      );
    }
  }

  /// A long blue train standing at the far platform.
  void _train(Canvas canvas) {
    canvas.drawRect(
      const Rect.fromLTRB(0, 150, storyWorldWidth, 196),
      fillOf(_coach),
    );
    canvas.drawRect(
      const Rect.fromLTRB(0, 168, storyWorldWidth, 172),
      fillOf(Color.lerp(StoryInk.paper, StoryInk.marigold, 0.2)!),
    );
    for (var x = 8.0; x < storyWorldWidth; x += 22) {
      canvas.drawRect(
        Rect.fromLTWH(x, 154, 14, 11),
        fillOf(StoryInk.windshield),
      );
      for (var b = 1; b < 4; b++) {
        canvas.drawLine(
          Offset(x, 154 + b * 2.75),
          Offset(x + 14, 154 + b * 2.75),
          strokeOf(_coach, 0.8),
        );
      }
    }
    for (final x in [128.0, 260.0]) {
      canvas.drawRect(Rect.fromLTRB(x, 150, x + 4, 196), fillOf(StoryInk.ink));
    }
  }

  /// The platform roof on iron pillars.
  void _canopy(Canvas canvas) {
    final iron = fillOf(Color.lerp(StoryInk.teal, StoryInk.ink, 0.45)!);
    canvas.drawRect(const Rect.fromLTRB(0, 0, storyWorldWidth, 14), iron);
    for (var x = 0.0; x < storyWorldWidth; x += 20) {
      canvas.drawPath(
        Path()
          ..moveTo(x, 14)
          ..lineTo(x + 10, 22)
          ..lineTo(x + 20, 14)
          ..close(),
        iron,
      );
    }
    for (final x in [24.0, 376.0]) {
      canvas.drawRect(Rect.fromLTRB(x - 3, 14, x + 3, ground), iron);
      canvas.drawLine(
        Offset(x, 40),
        Offset(x + (x < 200 ? 26 : -26), 16),
        strokeOf(iron.color, 3),
      );
    }
  }

  void _platform(Canvas canvas) {
    canvas.drawRect(
      const Rect.fromLTRB(0, 196, storyWorldWidth, storyWorldHeight),
      fillOf(StoryInk.footpath),
    );
    canvas.drawRect(
      const Rect.fromLTRB(0, 196, storyWorldWidth, 201),
      fillOf(StoryInk.marigold),
    );
    for (var x = 0.0; x < storyWorldWidth; x += 26) {
      canvas.drawLine(
        Offset(x, 206),
        Offset(x - 30, storyWorldHeight),
        strokeOf(StoryInk.shutter, 0.8),
      );
    }
  }

  /// The yellow board with its black bars, hung from the canopy. The art
  /// never writes words, so the station's name is left to the bars.
  void _board(Canvas canvas) {
    canvas.drawLine(
      const Offset(160, 22),
      const Offset(160, 34),
      strokeOf(StoryInk.ink, 1.2),
    );
    canvas.drawLine(
      const Offset(240, 22),
      const Offset(240, 34),
      strokeOf(StoryInk.ink, 1.2),
    );
    canvas.drawRect(
      const Rect.fromLTRB(146, 34, 254, 62),
      fillOf(StoryInk.ink),
    );
    canvas.drawRect(
      const Rect.fromLTRB(149, 37, 251, 59),
      fillOf(const Color(0xFFF2C233)),
    );
    for (final (y, w) in [(41.0, 70.0), (48.0, 86.0), (54.0, 56.0)]) {
      canvas.drawRect(
        Rect.fromLTWH(200 - w / 2, y, w, 3),
        fillOf(StoryInk.ink),
      );
    }
  }

  /// A steel tea trolley with its kettle and a stack of clay cups.
  void _trolley(Canvas canvas) {
    final steel = fillOf(Color.lerp(StoryInk.paper, StoryInk.ink, 0.28)!);
    canvas.drawRect(const Rect.fromLTRB(322, 176, 380, 210), steel);
    canvas.drawRect(
      const Rect.fromLTRB(318, 172, 384, 177),
      fillOf(StoryInk.paper),
    );
    canvas.drawCircle(const Offset(330, 216), 6, fillOf(StoryInk.ink));
    canvas.drawCircle(const Offset(372, 216), 6, fillOf(StoryInk.ink));
    canvas.drawRRect(
      RRect.fromLTRBR(352, 152, 374, 172, const Radius.circular(6)),
      steel,
    );
    for (var i = 0; i < 4; i++) {
      canvas.drawRect(
        Rect.fromLTWH(328, 164 - i * 3.0, 12, 3),
        fillOf(i.isEven ? StoryInk.brick : StoryInk.brickShade),
      );
    }
  }
}
