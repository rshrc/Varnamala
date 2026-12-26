import 'dart:ui';

import 'package:flame/components.dart';
import 'package:words625/views/story/scene/engine/story_palette.dart';
import 'package:words625/views/story/scene/engine/paint_kit.dart';

/// The Fort Kochi ferry jetty. The boat and the opposite shore sit behind
/// the landing so the characters can talk on the quay.
class KochiJettyBackdrop extends PositionComponent {
  KochiJettyBackdrop({
    this.vypin = false,
    this.newLanding = false,
    this.showFerry = true,
  }) : super(priority: -10);

  static const ground = 222.0;
  final bool vypin;
  final bool newLanding;
  final bool showFerry;

  late final Picture _picture = () {
    final recorder = PictureRecorder();
    _paint(Canvas(recorder));
    return recorder.endRecording();
  }();

  @override
  void render(Canvas canvas) => canvas.drawPicture(_picture);

  void _paint(Canvas canvas) {
    canvas.drawRect(
      const Rect.fromLTWH(0, 0, storyWorldWidth, 112),
      fillOf(StoryInk.skylineWindow),
    );
    canvas.drawCircle(Offset(vypin ? 71 : 340, 45), 19, fillOf(storyDawnGold));
    canvas.drawRect(
      const Rect.fromLTRB(0, 112, storyWorldWidth, 199),
      fillOf(StoryInk.windshield),
    );
    _shore(canvas);
    for (var i = 0; i < 14; i++) {
      final x = (i * 73 % 390).toDouble();
      final y = 119.0 + i * 5;
      canvas.drawLine(
        Offset(x, y),
        Offset(x + 11 + (i * 5 % 20), y),
        fillOf(StoryInk.paper.withValues(alpha: 0.68))..strokeWidth = 1.5,
      );
    }
    if (showFerry) _ferry(canvas);
    if (newLanding) {
      canvas.drawRect(
        const Rect.fromLTRB(14, 132, 78, 198),
        fillOf(StoryInk.marigoldShade),
      );
      canvas.drawRect(
        const Rect.fromLTRB(22, 139, 70, 192),
        fillOf(StoryInk.khaki),
      );
      canvas.drawRect(
        const Rect.fromLTRB(105, 177, 121, 198),
        fillOf(StoryInk.shutter),
      );
      canvas.drawLine(
        const Offset(75, 196),
        const Offset(121, 179),
        fillOf(StoryInk.denim)..strokeWidth = 3,
      );
    }
    if (vypin) {
      canvas.drawRect(
        const Rect.fromLTRB(14, 142, 64, 199),
        fillOf(StoryInk.leafShade),
      );
      canvas.drawRect(
        const Rect.fromLTRB(18, 150, 60, 192),
        fillOf(StoryInk.skyline),
      );
      canvas.drawRect(
        const Rect.fromLTRB(10, 138, 69, 145),
        fillOf(StoryInk.leaf),
      );
    }
    canvas.drawRect(
      const Rect.fromLTRB(0, 198, storyWorldWidth, storyWorldHeight),
      fillOf(StoryInk.footpath),
    );
    canvas.drawRect(
      const Rect.fromLTRB(0, 197, storyWorldWidth, 205),
      fillOf(StoryInk.shutter),
    );
    final seam = fillOf(StoryInk.shutter)..strokeWidth = 1;
    for (final x in [35.0, 113.0, 191.0, 269.0, 347.0]) {
      canvas.drawLine(
        Offset(x, 205),
        Offset((x - 200) * 1.16 + 200, storyWorldHeight),
        seam,
      );
    }
    for (final x in [18.0, 376.0]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, 183, 12, 31),
          const Radius.circular(3),
        ),
        fillOf(StoryInk.interior),
      );
      for (final y in [194.0, 198.0]) {
        canvas.drawLine(
          Offset(x, y),
          Offset(x + 12, y + 3),
          fillOf(StoryInk.khaki)..strokeWidth = 2,
        );
      }
    }
  }

  static void _shore(Canvas canvas) {
    final leaves = fillOf(StoryInk.leaf.withValues(alpha: 0.65));
    canvas.drawRect(const Rect.fromLTRB(0, 108, storyWorldWidth, 115), leaves);
    for (final (x, height) in [(33.0, 32.0), (77.0, 22.0), (369.0, 38.0)]) {
      canvas.drawLine(
        Offset(x, 110),
        Offset(x + 5, 110 - height),
        fillOf(StoryInk.leafShade)..strokeWidth = 2,
      );
      for (final dx in [-10.0, 0.0, 10.0]) {
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(x + 5 + dx, 110 - height),
            width: 16,
            height: 5,
          ),
          leaves,
        );
      }
    }
  }

  static void _ferry(Canvas canvas) {
    final hull = Path()
      ..moveTo(112, 163)
      ..lineTo(343, 163)
      ..lineTo(329, 181)
      ..lineTo(134, 181)
      ..close();
    canvas.drawPath(hull, fillOf(StoryInk.brickShade));
    canvas.drawRect(
      const Rect.fromLTRB(137, 127, 321, 163),
      fillOf(StoryInk.paper),
    );
    canvas.drawRect(
      const Rect.fromLTRB(131, 123, 323, 130),
      fillOf(StoryInk.brick),
    );
    canvas.drawRect(
      const Rect.fromLTRB(263, 110, 311, 123),
      fillOf(StoryInk.paper),
    );
    canvas.drawRect(
      const Rect.fromLTRB(270, 113, 302, 120),
      fillOf(StoryInk.denim),
    );
    for (var x = 145.0; x < 307; x += 25) {
      canvas.drawRect(Rect.fromLTWH(x, 135, 19, 14), fillOf(StoryInk.teal));
    }
    canvas.drawRect(
      const Rect.fromLTRB(137, 155, 321, 159),
      fillOf(StoryInk.teal),
    );
    canvas.drawLine(
      const Offset(139, 181),
      const Offset(26, 197),
      fillOf(StoryInk.khakiShade)..strokeWidth = 1.5,
    );
  }
}
