import 'dart:ui';

import 'package:flame/components.dart';
import 'package:words625/views/story/scene/engine/story_palette.dart';
import 'package:words625/views/story/scene/engine/paint_kit.dart';

/// A narrow Fort Kochi lane. Naseema's house has blue shutters under the
/// tiled eaves, and the tree from the photograph just outside.
class KochiLaneBackdrop extends PositionComponent {
  KochiLaneBackdrop({
    this.atHouse = false,
    this.openDoor = false,
    this.movingDoor = false,
  }) : super(priority: -10);

  final bool atHouse;
  final bool openDoor;
  final bool movingDoor;
  static const ground = 224.0;

  late final Picture _picture = () {
    final recorder = PictureRecorder();
    _paint(Canvas(recorder));
    return recorder.endRecording();
  }();

  @override
  void render(Canvas canvas) => canvas.drawPicture(_picture);

  void _paint(Canvas canvas) {
    canvas.drawRect(
      const Rect.fromLTWH(0, 0, storyWorldWidth, ground),
      fillOf(StoryInk.skylineWindow),
    );
    canvas.drawRect(
      const Rect.fromLTRB(0, 173, storyWorldWidth, ground),
      fillOf(StoryInk.footpath),
    );
    canvas.drawRect(
      const Rect.fromLTRB(0, ground, storyWorldWidth, storyWorldHeight),
      fillOf(StoryInk.khakiShade),
    );
    final wall = Rect.fromLTRB(atHouse ? 100 : 157, 69, 400, 205);
    canvas.drawRect(wall, fillOf(atHouse ? StoryInk.paper : StoryInk.shopWall));
    canvas.drawRect(
      Rect.fromLTRB(wall.left, 170, wall.right, wall.bottom),
      fillOf(atHouse ? StoryInk.khaki : StoryInk.brick),
    );
    final roof = Path()
      ..moveTo(wall.left - 12, 76)
      ..lineTo(wall.left + 8, 45)
      ..lineTo(400, 45)
      ..lineTo(400, 76)
      ..close();
    canvas.drawPath(roof, fillOf(StoryInk.brick));
    for (var x = wall.left + 12; x < 399; x += 17) {
      canvas.drawLine(
        Offset(x, 48),
        Offset(x - 7, 75),
        fillOf(StoryInk.brickShade)..strokeWidth = 2,
      );
    }
    final door = Rect.fromLTRB(
      atHouse ? 190 : 277,
      106,
      atHouse ? 254 : 347,
      205,
    );
    canvas.drawRect(door.inflate(3), fillOf(StoryInk.paper));
    canvas.drawRect(
      door,
      fillOf(
        openDoor || movingDoor
            ? StoryInk.interior
            : atHouse
            ? StoryInk.teal
            : StoryInk.shutter,
      ),
    );
    canvas.drawRect(
      Rect.fromLTRB(
        door.left - 3,
        door.bottom - 3,
        door.right + 6,
        door.bottom + 4,
      ),
      fillOf(StoryInk.footpath),
    );
    if (openDoor) {
      canvas.drawPath(
        Path()
          ..moveTo(door.left, door.top)
          ..lineTo(door.left + 20, door.top + 15)
          ..lineTo(door.left + 20, door.bottom - 7)
          ..lineTo(door.left, door.bottom)
          ..close(),
        fillOf(StoryInk.teal),
      );
    } else if (!movingDoor) {
      for (var x = door.left + 8; x < door.right; x += 11) {
        canvas.drawLine(
          Offset(x, door.top + 5),
          Offset(x, door.bottom - 4),
          fillOf(StoryInk.denim.withValues(alpha: 0.38))..strokeWidth = 1.5,
        );
      }
      canvas.drawCircle(
        Offset(door.right - 9, 155),
        2.5,
        fillOf(StoryInk.marigold),
      );
    }
    final window = Rect.fromLTWH(atHouse ? 299 : 179, 111, 49, 37);
    canvas.drawRect(window.inflate(3), fillOf(StoryInk.brickShade));
    canvas.drawRect(window, fillOf(StoryInk.skyline));
    canvas.drawLine(
      window.topCenter,
      window.bottomCenter,
      fillOf(StoryInk.teal)..strokeWidth = 3,
    );
    canvas.drawLine(
      window.centerLeft,
      window.centerRight,
      fillOf(StoryInk.teal)..strokeWidth = 3,
    );
    if (!atHouse) {
      canvas.drawRect(
        const Rect.fromLTRB(117, 124, 123, 185),
        fillOf(StoryInk.brickShade),
      );
      canvas.drawOval(
        const Rect.fromLTRB(94, 100, 145, 136),
        fillOf(StoryInk.leaf),
      );
    }
    _tree(canvas);
  }

  void _tree(Canvas canvas) {
    final x = atHouse ? 63.0 : 92.0;
    canvas.drawPath(
      Path()
        ..moveTo(x - 7, 205)
        ..quadraticBezierTo(x + 8, 155, x + 3, 100)
        ..lineTo(x + 12, 100)
        ..quadraticBezierTo(x + 14, 151, x + 6, 205)
        ..close(),
      fillOf(StoryInk.brickShade),
    );
    for (final (dx, y, width) in [
      (-17.0, 98.0, 55.0),
      (16.0, 100.0, 60.0),
      (1.0, 80.0, 67.0),
    ]) {
      canvas.drawOval(
        Rect.fromCenter(center: Offset(x + dx, y), width: width, height: 36),
        fillOf(y < 90 ? StoryInk.leaf : StoryInk.leafShade),
      );
    }
  }
}
