import 'dart:ui';

import 'package:words625/views/story/scene/bubbles/bubble_icon_pen.dart';
import 'package:words625/views/story/scene/engine/story_palette.dart';

const libraryIcons = <String, BubbleIconPainter>{
  'book': _book,
  'box': _box,
  'lock': _lock,
  'tree': _tree,
  'window': _window,
  'letter': _letter,
  'boat': _boat,
};

void _book(BubbleIconPen pen) {
  final BubbleIconPen(:canvas, :c, :stroke) = pen;
  final pages = Rect.fromCenter(center: c, width: 20, height: 15);
  canvas.drawRect(pages, Paint()..color = StoryInk.paper);
  canvas.drawRect(pages, stroke);
  canvas.drawLine(c.translate(0, -7), c.translate(0, 7), stroke);
  for (final y in [-2.0, 2.0]) {
    canvas.drawLine(c.translate(-7, y), c.translate(-3, y), stroke);
    canvas.drawLine(c.translate(3, y), c.translate(7, y), stroke);
  }
}

void _box(BubbleIconPen pen) {
  final BubbleIconPen(:canvas, :c, :stroke) = pen;
  final body = Rect.fromCenter(
    center: c.translate(0, 2),
    width: 18,
    height: 13,
  );
  final lid = Rect.fromCenter(center: c.translate(0, -5), width: 20, height: 5);
  canvas.drawRect(body, Paint()..color = StoryInk.khaki);
  canvas.drawRect(body, stroke);
  canvas.drawRect(lid, Paint()..color = StoryInk.marigold);
  canvas.drawRect(lid, stroke);
  canvas.drawLine(c.translate(-2, 0), c.translate(2, 0), stroke);
}

void _lock(BubbleIconPen pen) {
  final BubbleIconPen(:canvas, :c, :stroke, :ink) = pen;
  canvas.drawRRect(
    RRect.fromRectAndRadius(
      Rect.fromCenter(center: c.translate(0, -3), width: 8, height: 13),
      const Radius.circular(4),
    ),
    stroke,
  );
  final body = Rect.fromCenter(
    center: c.translate(0, 3),
    width: 15,
    height: 11,
  );
  canvas.drawRect(body, Paint()..color = StoryInk.marigold);
  canvas.drawRect(body, stroke);
  canvas.drawCircle(c.translate(0, 3), 1.5, ink);
}

void _tree(BubbleIconPen pen) {
  final BubbleIconPen(:canvas, :c) = pen;
  canvas.drawRect(
    Rect.fromLTWH(c.dx - 2, c.dy + 1, 4, 8),
    Paint()..color = StoryInk.brickShade,
  );
  final leaves = Paint()..color = StoryInk.leaf;
  canvas.drawCircle(c.translate(-5, -2), 5, leaves);
  canvas.drawCircle(c.translate(5, -2), 5, leaves);
  canvas.drawCircle(c.translate(0, -5), 6, leaves);
}

void _window(BubbleIconPen pen) {
  final BubbleIconPen(:canvas, :c, :stroke) = pen;
  final frame = Rect.fromCenter(center: c, width: 16, height: 17);
  canvas.drawRect(frame, Paint()..color = StoryInk.windshield);
  canvas.drawRect(frame, stroke);
  canvas.drawLine(c.translate(0, -8), c.translate(0, 8), stroke);
  canvas.drawLine(c.translate(-8, 0), c.translate(8, 0), stroke);
}

void _letter(BubbleIconPen pen) {
  final BubbleIconPen(:canvas, :c, :stroke) = pen;
  final envelope = Rect.fromCenter(center: c, width: 18, height: 13);
  canvas.drawRect(envelope, Paint()..color = StoryInk.khaki);
  canvas.drawRect(envelope, stroke);
  canvas.drawLine(envelope.topLeft, c.translate(0, 2), stroke);
  canvas.drawLine(c.translate(0, 2), envelope.topRight, stroke);
}

void _boat(BubbleIconPen pen) {
  final BubbleIconPen(:canvas, :c, :stroke) = pen;
  canvas.drawRect(
    Rect.fromLTWH(c.dx - 6, c.dy - 5, 11, 6),
    Paint()..color = StoryInk.teal,
  );
  canvas.drawPath(
    Path()
      ..moveTo(c.dx - 10, c.dy + 1)
      ..lineTo(c.dx + 10, c.dy + 1)
      ..lineTo(c.dx + 6, c.dy + 7)
      ..lineTo(c.dx - 6, c.dy + 7)
      ..close(),
    Paint()..color = StoryInk.brick,
  );
  canvas.drawLine(c.translate(-7, 9), c.translate(7, 9), stroke);
}
