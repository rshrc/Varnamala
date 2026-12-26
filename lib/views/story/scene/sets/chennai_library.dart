import 'dart:ui';

import 'package:flame/components.dart';
import 'package:words625/views/story/scene/engine/story_palette.dart';
import 'package:words625/views/story/scene/engine/paint_kit.dart';

/// The street library as the neighbours find it and after they reopen it.
class ChennaiLibraryBackdrop extends PositionComponent {
  ChennaiLibraryBackdrop({this.closed = false, this.wet = false})
    : super(priority: -10);

  static const ground = 224.0;
  final bool closed;
  final bool wet;

  late final Picture _picture = () {
    final recorder = PictureRecorder();
    final canvas = Canvas(recorder);
    _paint(canvas);
    return recorder.endRecording();
  }();

  @override
  void render(Canvas canvas) => canvas.drawPicture(_picture);

  void _paint(Canvas canvas) {
    canvas.drawRect(
      const Rect.fromLTWH(0, 0, storyWorldWidth, ground),
      fillOf(closed ? StoryInk.footpath : StoryInk.skylineWindow),
    );
    canvas.drawRect(
      const Rect.fromLTRB(0, 192, storyWorldWidth, ground),
      fillOf(StoryInk.shutter),
    );
    canvas.drawRect(
      const Rect.fromLTRB(0, ground, storyWorldWidth, storyWorldHeight),
      fillOf(StoryInk.khakiShade),
    );
    for (final x in [30.0, 114.0, 198.0, 282.0, 366.0]) {
      canvas.drawLine(
        Offset(x, ground),
        Offset((x - 200) * 1.24 + 200, storyWorldHeight),
        fillOf(StoryInk.khaki)..strokeWidth = 1,
      );
    }
    canvas.drawRect(
      const Rect.fromLTRB(20, 44, 146, 195),
      fillOf(StoryInk.brickShade),
    );
    canvas.drawRect(
      const Rect.fromLTRB(27, 50, 139, 190),
      fillOf(StoryInk.shopWall),
    );
    for (final shelf in [89.0, 133.0, 177.0]) {
      if (!closed) _books(canvas, shelf, wet && shelf == 177);
      canvas.drawRect(
        Rect.fromLTWH(26, shelf, 114, 5),
        fillOf(StoryInk.brickShade),
      );
    }
    canvas.drawRect(
      const Rect.fromLTRB(247, 47, 369, 140),
      fillOf(StoryInk.leafShade),
    );
    canvas.drawRect(
      const Rect.fromLTRB(254, 53, 362, 133),
      fillOf(wet ? StoryInk.skyline : StoryInk.windshield),
    );
    for (final x in [278.0, 306.0, 334.0]) {
      canvas.drawRect(Rect.fromLTWH(x, 53, 3, 80), fillOf(StoryInk.leafShade));
    }
    canvas.drawRect(
      const Rect.fromLTRB(250, 91, 366, 95),
      fillOf(StoryInk.leafShade),
    );
    canvas.drawRect(
      const Rect.fromLTRB(241, 136, 375, 144),
      fillOf(StoryInk.shutter),
    );
    if (closed) {
      canvas.drawRect(
        const Rect.fromLTRB(154, 182, 211, 219),
        fillOf(StoryInk.khaki),
      );
      canvas.drawRect(
        const Rect.fromLTRB(152, 177, 213, 185),
        fillOf(StoryInk.khakiShade),
      );
      canvas.drawRect(
        const Rect.fromLTRB(177, 187, 189, 200),
        fillOf(StoryInk.paper),
      );
    }
    if (wet) {
      final puddle = fillOf(StoryInk.teal.withValues(alpha: 0.3));
      canvas.drawOval(const Rect.fromLTRB(243, 224, 377, 246), puddle);
      canvas.drawOval(const Rect.fromLTRB(222, 235, 310, 252), puddle);
      for (final y in [157.0, 178.0, 201.0]) {
        canvas.drawOval(Rect.fromLTWH(343, y, 2, 8), fillOf(StoryInk.teal));
      }
    }
  }

  void _books(Canvas canvas, double shelf, bool empty) {
    if (empty) return;
    const colours = [
      StoryInk.teal,
      StoryInk.marigold,
      StoryInk.leaf,
      StoryInk.brick,
      StoryInk.paper,
    ];
    for (var i = 0; i < 10; i++) {
      final x = 33.0 + i * 10;
      final height = 19.0 + (i * 7 + shelf.toInt()) % 15;
      canvas.drawRect(
        Rect.fromLTWH(x, shelf - height, 7, height),
        fillOf(colours[(i + shelf.toInt()) % colours.length]),
      );
      canvas.drawRect(
        Rect.fromLTWH(x + 1, shelf - 7, 5, 2),
        fillOf(StoryInk.ink.withValues(alpha: 0.25)),
      );
    }
  }
}
