import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:words625/views/story/scene/engine/idle_bit.dart';
import 'package:words625/views/story/scene/engine/story_palette.dart';

/// `bg.veg_corner`: Muniamma's corner, where two lanes meet under a neem
/// tree. A faded beach umbrella, a brass scale, a milk booth across the
/// lane, and a wall of old cinema posters. Muniamma sits on her mat; her
/// heaps are drawn in front of her by [VegHeaps].
class VegCornerBackdrop extends PositionComponent {
  VegCornerBackdrop() : super(priority: -10);

  late final Picture _picture = () {
    final recorder = PictureRecorder();
    _paint(Canvas(recorder));
    return recorder.endRecording();
  }();

  @override
  void render(Canvas canvas) => canvas.drawPicture(_picture);

  static void _paint(Canvas canvas) {
    canvas.drawRect(
      const Rect.fromLTWH(0, 0, storyWorldWidth, storyWorldHeight),
      Paint()..color = StoryInk.paper,
    );
    // The wall behind: plaster, and old cinema posters pasted over each
    // other, torn at the corners.
    canvas.drawRect(
      const Rect.fromLTRB(0, 90, 400, 200),
      Paint()..color = Color.lerp(StoryInk.paper, StoryInk.khaki, 0.5)!,
    );
    for (final (x, y, w, h, c) in [
      (20.0, 104.0, 40.0, 54.0, StoryInk.teal),
      (54.0, 110.0, 36.0, 48.0, StoryInk.brick),
      (290.0, 100.0, 42.0, 56.0, StoryInk.marigold),
      (326.0, 108.0, 38.0, 50.0, StoryInk.leaf),
    ]) {
      canvas.drawRect(
        Rect.fromLTWH(x, y, w, h),
        Paint()..color = c.withValues(alpha: 0.75),
      );
      // A face on every poster: the star, big.
      canvas.drawCircle(
        Offset(x + w / 2, y + h * 0.4),
        w * 0.2,
        Paint()..color = StoryInk.skinWarm.withValues(alpha: 0.8),
      );
      canvas.drawRect(
        Rect.fromLTWH(x + 4, y + h - 12, w - 8, 6),
        Paint()..color = StoryInk.paper.withValues(alpha: 0.7),
      );
      canvas.drawPath(
        Path()
          ..moveTo(x + w, y)
          ..lineTo(x + w - 9, y)
          ..lineTo(x + w, y + 10)
          ..close(),
        Paint()..color = Color.lerp(StoryInk.paper, StoryInk.khaki, 0.5)!,
      );
    }
    // The milk booth across the lane: a small blue kiosk.
    canvas.drawRect(
      const Rect.fromLTRB(150, 120, 196, 196),
      Paint()..color = Color.lerp(StoryInk.teal, StoryInk.paper, 0.2)!,
    );
    canvas.drawRect(
      const Rect.fromLTRB(156, 132, 190, 156),
      Paint()..color = StoryInk.interior,
    );
    canvas.drawRect(
      const Rect.fromLTRB(146, 114, 200, 122),
      Paint()..color = StoryInk.paper,
    );
    // The neem: trunk and a wide crown of small leaves.
    canvas.drawPath(
      Path()
        ..moveTo(232, 204)
        ..cubicTo(236, 160, 228, 120, 240, 80)
        ..lineTo(252, 80)
        ..cubicTo(248, 124, 256, 160, 254, 204)
        ..close(),
      Paint()..color = StoryInk.brickShade,
    );
    final leaf = Paint()..color = StoryInk.leaf;
    final leafLight = Paint()
      ..color = Color.lerp(StoryInk.leaf, StoryInk.paper, 0.25)!;
    for (final (x, y, r) in [
      (210.0, 70.0, 30.0),
      (250.0, 52.0, 34.0),
      (290.0, 70.0, 28.0),
      (232.0, 34.0, 22.0),
      (274.0, 30.0, 20.0),
    ]) {
      canvas.drawCircle(Offset(x, y), r, leaf);
    }
    for (final (x, y, r) in [
      (244.0, 40.0, 12.0),
      (272.0, 58.0, 10.0),
      (212.0, 60.0, 9.0),
    ]) {
      canvas.drawCircle(Offset(x, y), r, leafLight);
    }
    // The lane: packed earth and a strip of road.
    canvas.drawRect(
      const Rect.fromLTRB(0, 196, 400, 260),
      Paint()..color = Color.lerp(StoryInk.footpath, StoryInk.khaki, 0.35)!,
    );
    canvas.drawRect(
      const Rect.fromLTRB(0, 196, 400, 199),
      Paint()..color = StoryInk.ink.withValues(alpha: 0.12),
    );
    // Her umbrella: a big faded beach umbrella, stripes gone pale.
    canvas.drawLine(
      const Offset(300, 214),
      const Offset(296, 120),
      Paint()
        ..color = StoryInk.ink
        ..strokeWidth = 1.6,
    );
    final canopy = Path()
      ..moveTo(236, 132)
      ..quadraticBezierTo(296, 92, 356, 132)
      ..close();
    canvas.drawPath(
      canopy,
      Paint()..color = Color.lerp(StoryInk.brick, StoryInk.paper, 0.35)!,
    );
    canvas.save();
    canvas.clipPath(canopy);
    for (var x = 236.0; x < 360; x += 20) {
      canvas.drawRect(
        Rect.fromLTWH(x, 90, 10, 50),
        Paint()..color = Color.lerp(StoryInk.marigold, StoryInk.paper, 0.45)!,
      );
    }
    canvas.restore();
    // Her mat.
    canvas.drawRect(
      const Rect.fromLTRB(244, 206, 356, 214),
      Paint()..color = Color.lerp(StoryInk.leaf, StoryInk.khaki, 0.5)!,
    );
  }
}

/// Muniamma's heaps on their gunny sacks, in front of her: tomatoes,
/// onions, green chillies, brinjals, a bundle of drumsticks, curry leaves,
/// and the brass scale with its weights.
class VegHeaps extends PositionComponent {
  VegHeaps() : super(priority: 6);

  late final Picture _picture = () {
    final recorder = PictureRecorder();
    _paint(Canvas(recorder));
    return recorder.endRecording();
  }();

  @override
  void render(Canvas canvas) => canvas.drawPicture(_picture);

  static void _paint(Canvas canvas) {
    final sack = Paint()
      ..color = Color.lerp(StoryInk.khaki, StoryInk.khakiShade, 0.4)!;
    canvas.drawRRect(
      RRect.fromLTRBR(240, 210, 362, 232, const Radius.circular(4)),
      sack,
    );
    void heap(double cx, Color c, Color shine, {double r = 4.2, int rows = 3}) {
      for (var row = 0; row < rows; row++) {
        final n = rows - row + 1;
        for (var i = 0; i < n; i++) {
          final x = cx + (i - (n - 1) / 2) * r * 1.8;
          final y = 214 - row * r * 1.5;
          canvas.drawCircle(Offset(x, y), r, Paint()..color = c);
          canvas.drawCircle(
            Offset(x - r * 0.3, y - r * 0.3),
            r * 0.25,
            Paint()..color = shine,
          );
        }
      }
    }

    heap(
      258,
      StoryInk.brick,
      StoryInk.paper.withValues(alpha: 0.5),
    ); // tomatoes
    heap(
      286,
      Color.lerp(StoryInk.brick, StoryInk.paper, 0.4)!,
      StoryInk.paper.withValues(alpha: 0.4),
    ); // onions
    heap(
      316,
      const Color(0xFF5B3A6B),
      StoryInk.paper.withValues(alpha: 0.3),
      r: 4.8,
    ); // brinjals
    // Green chillies, a loose pile.
    final chilli = Paint()
      ..color = StoryInk.leaf
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 9; i++) {
      final a = i * 0.7;
      canvas.drawLine(
        Offset(340 + math.cos(a) * 4, 212 + math.sin(a) * 2),
        Offset(346 + math.cos(a + 1) * 6, 210 + math.sin(a + 1) * 3),
        chilli,
      );
    }
    // Drumsticks lying across the front, and a bundle of curry leaves.
    final stick = Paint()
      ..color = StoryInk.leafShade
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 4; i++) {
      canvas.drawLine(
        Offset(246, 226 + i * 1.6),
        Offset(300, 222 + i * 1.6),
        stick,
      );
    }
    for (var i = 0; i < 6; i++) {
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(320 + i * 4, 226 - (i % 2) * 2),
          width: 4,
          height: 7,
        ),
        Paint()..color = StoryInk.leaf,
      );
    }
    // The brass scale.
    final brass = Paint()..color = StoryInk.marigoldShade;
    canvas.drawLine(
      const Offset(368, 196),
      const Offset(368, 228),
      brass..strokeWidth = 1.6,
    );
    canvas.drawLine(const Offset(356, 198), const Offset(380, 198), brass);
    for (final x in [356.0, 380.0]) {
      canvas.drawLine(
        Offset(x, 198),
        Offset(x, 206),
        Paint()
          ..color = StoryInk.ink.withValues(alpha: 0.5)
          ..strokeWidth = 0.6,
      );
      canvas.drawArc(
        Rect.fromCenter(center: Offset(x, 206), width: 12, height: 6),
        0,
        math.pi,
        true,
        Paint()..color = StoryInk.marigoldShade,
      );
    }
  }
}

/// A street dog asleep by the milk booth, one ear twitching.
class CornerDog extends IdleBit {
  CornerDog() : super(seconds: 1, chance: 0.5, position: Vector2(176, 206));

  @override
  void render(Canvas canvas) {
    final fur = Paint()
      ..color = Color.lerp(StoryInk.khakiShade, StoryInk.brickShade, 0.3)!;
    canvas.drawOval(const Rect.fromLTRB(-16, -8, 12, 2), fur);
    canvas.drawCircle(const Offset(12, -5), 5, fur);
    final twitch = math.sin(t * math.pi * 4) * 0.4 * math.sin(t * math.pi);
    canvas.save();
    canvas.translate(13, -9);
    canvas.rotate(-0.4 + twitch);
    canvas.drawOval(
      const Rect.fromLTRB(-2, -5, 2, 1),
      Paint()..color = StoryInk.brickShade,
    );
    canvas.restore();
    canvas.drawLine(
      const Offset(14.4, -4.4),
      const Offset(16, -4.4),
      Paint()
        ..color = StoryInk.ink
        ..strokeWidth = 0.8,
    );
  }
}
