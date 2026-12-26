import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:words625/views/story/scene/engine/idle_bit.dart';
import 'package:words625/views/story/scene/engine/story_palette.dart';
import 'package:words625/views/story/scene/engine/limb.dart';

/// A paper kite high over the roofs, its line running down to the hand that
/// flies it. Every so often it dips and recovers on a gust.
///
/// The line is tied to [hand] itself, read every frame, so it follows the
/// arm through every breath and shrug of the child holding it.
class KiteInSky extends IdleBit {
  KiteInSky({required this.hand, required Vector2 at})
    : super(seconds: 2.2, chance: 0.7, position: at, priority: 3);

  /// The arm holding the line.
  final Limb hand;

  @override
  void render(Canvas canvas) {
    // The gust: a dip to one side and back, with a flutter of the tail.
    final gust = math.sin(t * math.pi);
    final dip = Offset(-gust * 9, gust * 6);
    final tilt = -0.35 - gust * 0.45 + math.sin(t * math.pi * 6) * 0.08 * gust;

    // Where the hand is now, in this component's coordinates.
    final local = Vector2(
      -hand.fore * math.sin(hand.bend),
      hand.upper + hand.fore * math.cos(hand.bend),
    );
    final held = absoluteToLocal(hand.absolutePositionOf(local)).toOffset();

    // The line, sagging a little under its own weight.
    final bridle = dip + const Offset(0, 6);
    final mid = Offset.lerp(held, bridle, 0.5)! + const Offset(6, 10);
    canvas.drawPath(
      Path()
        ..moveTo(held.dx, held.dy)
        ..quadraticBezierTo(mid.dx, mid.dy, bridle.dx, bridle.dy),
      Paint()
        ..color = StoryInk.ink.withValues(alpha: 0.55)
        ..strokeWidth = 0.7
        ..style = PaintingStyle.stroke,
    );

    canvas.save();
    canvas.translate(dip.dx, dip.dy);
    canvas.rotate(tilt);
    // A fighter kite: a diamond, two colours, a bamboo spine and bow.
    const w = 13.0;
    const h = 16.0;
    final top = Path()
      ..moveTo(0, -h)
      ..lineTo(w, 0)
      ..lineTo(-w, 0)
      ..close();
    final bottom = Path()
      ..moveTo(-w, 0)
      ..lineTo(w, 0)
      ..lineTo(0, h * 0.8)
      ..close();
    canvas.drawPath(top, Paint()..color = StoryInk.marigold);
    canvas.drawPath(bottom, Paint()..color = StoryInk.brick);
    final stick = Paint()
      ..color = StoryInk.brickShade
      ..strokeWidth = 0.8
      ..style = PaintingStyle.stroke;
    canvas.drawLine(const Offset(0, -h), Offset(0, h * 0.8), stick);
    canvas.drawPath(
      Path()
        ..moveTo(-w, 0)
        ..quadraticBezierTo(0, -h * 0.5, w, 0),
      stick,
    );
    // The tail: three paper bows down a string, flicking in the gust.
    final tail = Paint()
      ..color = StoryInk.ink.withValues(alpha: 0.5)
      ..strokeWidth = 0.6
      ..style = PaintingStyle.stroke;
    final flick = math.sin(t * math.pi * 4) * 5 * gust;
    final end = Offset(4 + flick, h * 0.8 + 24);
    canvas.drawPath(
      Path()
        ..moveTo(0, h * 0.8)
        ..quadraticBezierTo(6 - flick, h * 0.8 + 12, end.dx, end.dy),
      tail,
    );
    final bow = Paint()..color = StoryInk.teal;
    for (final f in [0.35, 0.65, 1.0]) {
      final p = Offset.lerp(Offset(0, h * 0.8), end, f)!;
      canvas.drawPath(
        Path()
          ..moveTo(p.dx - 3, p.dy - 1.6)
          ..lineTo(p.dx + 3, p.dy + 1.6)
          ..lineTo(p.dx + 3, p.dy - 1.6)
          ..lineTo(p.dx - 3, p.dy + 1.6)
          ..close(),
        bow,
      );
    }
    canvas.restore();
  }
}
