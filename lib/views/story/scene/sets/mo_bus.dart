import 'dart:ui';

import 'package:flame/components.dart';
import 'package:words625/views/story/scene/engine/idle_bit.dart';
import 'package:words625/views/story/scene/engine/paint_kit.dart';
import 'package:words625/views/story/scene/engine/story_palette.dart';

/// `bg.mo_bus`: inside a Bhubaneswar city bus. A row of windows with the
/// city going by, steel poles, hanging straps, the backs of the seats.
class MoBusBackdrop extends PositionComponent {
  MoBusBackdrop() : super(priority: -10);

  static const double ground = 226;

  late final Picture _picture = recordPicture(_paint);

  @override
  void render(Canvas canvas) => canvas.drawPicture(_picture);

  static final _panel = Color.lerp(StoryInk.paper, StoryInk.teal, 0.12)!;
  static final _steel = Color.lerp(StoryInk.paper, StoryInk.ink, 0.3)!;
  static final _seat = Color.lerp(StoryInk.teal, StoryInk.ink, 0.15)!;

  void _paint(Canvas canvas) {
    // The wall with the windows cut out of it, so the street shows through.
    final wall = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(const Rect.fromLTWH(0, 0, storyWorldWidth, ground));
    for (var x = 8.0; x < storyWorldWidth; x += 98) {
      wall.addRRect(
        RRect.fromLTRBR(x, 34, x + 86, 112, const Radius.circular(6)),
      );
    }
    canvas.drawPath(wall, fillOf(_panel));
    canvas.drawRect(
      const Rect.fromLTRB(0, 0, storyWorldWidth, 18),
      fillOf(Color.lerp(_panel, StoryInk.ink, 0.12)!),
    );
    // The windows: the street shows through in MoBusStreet, so these are
    // only the frames and a stripe of livery under them.
    for (var x = 8.0; x < storyWorldWidth; x += 98) {
      canvas.drawRRect(
        RRect.fromLTRBR(x, 34, x + 86, 112, const Radius.circular(6)),
        strokeOf(StoryInk.ink, 3),
      );
    }
    canvas.drawRect(
      const Rect.fromLTRB(0, 118, storyWorldWidth, 124),
      fillOf(StoryInk.teal),
    );
    canvas.drawRect(
      const Rect.fromLTRB(0, 124, storyWorldWidth, 128),
      fillOf(StoryInk.marigold),
    );
    // The overhead rail and straps.
    canvas.drawLine(
      const Offset(0, 24),
      const Offset(storyWorldWidth, 24),
      strokeOf(_steel, 3),
    );
    for (var x = 30.0; x < storyWorldWidth; x += 44) {
      canvas.drawLine(
        Offset(x, 24),
        Offset(x, 40),
        strokeOf(StoryInk.ink, 1.6),
      );
      canvas.drawCircle(Offset(x, 45), 5, strokeOf(StoryInk.marigoldShade, 2));
    }
    // Poles, floor to roof.
    for (final x in [56.0, 344.0]) {
      canvas.drawLine(Offset(x, 18), Offset(x, ground), strokeOf(_steel, 4));
      canvas.drawLine(
        Offset(x - 1.2, 18),
        Offset(x - 1.2, ground),
        strokeOf(StoryInk.paper.withValues(alpha: 0.5), 1),
      );
    }
    // Seat backs: rounded blue, a steel grab bar along each top.
    for (var x = 4.0; x < storyWorldWidth; x += 66) {
      canvas.drawRRect(
        RRect.fromLTRBR(x, 150, x + 54, 214, const Radius.circular(10)),
        fillOf(_seat),
      );
      canvas.drawLine(
        Offset(x + 6, 152),
        Offset(x + 48, 152),
        strokeOf(_steel, 3),
      );
      canvas.drawRRect(
        RRect.fromLTRBR(x + 6, 162, x + 48, 206, const Radius.circular(6)),
        fillOf(Color.lerp(_seat, StoryInk.paper, 0.12)!),
      );
    }
    // The floor: ribbed rubber.
    canvas.drawRect(
      const Rect.fromLTRB(0, ground, storyWorldWidth, storyWorldHeight),
      fillOf(StoryInk.road),
    );
    for (var x = 0.0; x < storyWorldWidth; x += 8) {
      canvas.drawLine(
        Offset(x, ground + 2),
        Offset(x - 10, storyWorldHeight),
        strokeOf(StoryInk.ink.withValues(alpha: 0.4), 1),
      );
    }
  }
}

/// The city sliding past the windows: trees, a temple tower, shop fronts.
/// Drawn behind the bus, which frames it.
class MoBusStreet extends IdleBit {
  MoBusStreet()
    : super(seconds: 5.4, chance: 1, position: Vector2.zero(), priority: -11);

  double _scroll = 0;

  @override
  void update(double dt) {
    super.update(dt);
    if (t > 0) _scroll = (_scroll + dt * 60) % 240;
  }

  @override
  void render(Canvas canvas) {
    canvas.save();
    canvas.clipRect(const Rect.fromLTRB(0, 34, storyWorldWidth, 112));
    canvas.drawRect(
      const Rect.fromLTRB(0, 34, storyWorldWidth, 112),
      fillOf(StoryInk.skylineWindow),
    );
    for (var k = -1; k < 3; k++) {
      final x0 = k * 240.0 - _scroll;
      // Shop fronts.
      for (var i = 0; i < 4; i++) {
        canvas.drawRect(
          Rect.fromLTWH(x0 + i * 60, 76, 54, 36),
          fillOf(
            [
              StoryInk.khaki,
              StoryInk.skyline,
              StoryInk.shopWall,
              StoryInk.khakiShade,
            ][i],
          ),
        );
        canvas.drawRect(
          Rect.fromLTWH(x0 + i * 60, 76, 54, 5),
          fillOf(
            [
              StoryInk.brick,
              StoryInk.teal,
              StoryInk.marigold,
              StoryInk.leaf,
            ][i],
          ),
        );
      }
      // A tree, and a temple tower far behind.
      canvas.drawCircle(Offset(x0 + 40, 62), 16, fillOf(StoryInk.leaf));
      canvas.drawPath(
        Path()
          ..moveTo(x0 + 150, 76)
          ..quadraticBezierTo(x0 + 150, 46, x0 + 162, 40)
          ..quadraticBezierTo(x0 + 174, 46, x0 + 174, 76)
          ..close(),
        fillOf(Color.lerp(StoryInk.khakiShade, StoryInk.paper, 0.3)!),
      );
      // A lamp post whipping by.
      canvas.drawLine(
        Offset(x0 + 210, 112),
        Offset(x0 + 210, 50),
        strokeOf(StoryInk.shutter, 2),
      );
    }
    canvas.restore();
  }
}
