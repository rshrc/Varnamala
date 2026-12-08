import 'dart:ui';

import 'package:flame/components.dart';
import 'package:words625/views/katha/scene/characters/shared_parts.dart';
import 'package:words625/views/katha/scene/engine/cutout_rig.dart';
import 'package:words625/views/katha/scene/engine/face.dart';
import 'package:words625/views/katha/scene/engine/katha_palette.dart';
import 'package:words625/views/katha/scene/engine/limb.dart';
import 'package:words625/views/katha/scene/engine/rig_part.dart';

/// Kavin: ten, Lakshmi aunty's grandson, who will teach Riya Tamil and charge
/// her in comics. Hair oiled flat with a side parting, a striped T-shirt,
/// khaki shorts, chappals. The same rig as the grown-ups, built small.
///
/// [kite] raises his arm to hold a kite's line; the kite itself is drawn by
/// `KiteInSky`, which ties its line to that hand. He gestures with the other
/// arm, so the line never jumps.
CutoutRig buildKavin({
  required String id,
  required Vector2 feet,
  double facing = 1,
  bool kite = false,
  bool comics = false,
}) {
  const headRadius = 15.0;
  final skin = Color.lerp(KathaInk.skinWarm, KathaInk.skinDeep, 0.35)!;
  final face = Face(facing: facing, radius: headRadius, skin: skin);
  final head = RigPart(
    position: Vector2(0, -102),
    priority: 1,
    draw: (canvas, _) => drawHead(
      canvas,
      radius: headRadius,
      skin: skin,
      hair: (canvas, r) => _kavinHair(canvas, r, facing),
    ),
  );
  // The kite arm is the one on the side he faces.
  final kiteLeft = kite && facing < 0;
  final kiteRight = kite && facing >= 0;
  final leftArm = Limb(
    position: Vector2(-13, -82),
    restAngle: kiteLeft ? 2.4 : 0.1,
    outward: 1,
    bend: kiteLeft ? -0.3 : -0.1,
    sleeveLength: 10,
    sleeve: KathaInk.teal,
    skin: skin,
    priority: 2,
    held: kiteLeft ? _drawSpool : null,
  );
  final rightArm = Limb(
    position: Vector2(13, -82),
    restAngle: kiteRight ? -2.4 : -0.1,
    outward: -1,
    bend: kiteRight ? 0.3 : 0.1,
    sleeveLength: 10,
    sleeve: KathaInk.teal,
    skin: skin,
    priority: 3,
    held: kiteRight ? _drawSpool : (comics ? _drawComics : null),
  );
  return CutoutRig(
    actorId: id,
    linkColor: KathaInk.teal,
    position: feet,
    headRadius: headRadius,
    legs: RigPart(draw: (canvas, _) => _drawShorts(canvas, skin)),
    torso: RigPart(
      priority: 1,
      draw: (canvas, _) => _drawStripedTee(canvas, skin),
    ),
    head: head,
    face: face,
    leftArm: leftArm,
    rightArm: rightArm,
    gestureArm: kite ? (kiteRight ? leftArm : rightArm) : rightArm,
  )..scale = Vector2.all(kavinScale);
}

/// How much smaller than a grown-up he is drawn.
const double kavinScale = 0.66;

/// Oiled flat and combed, a side parting, one cowlick that will not stay down.
void _kavinHair(Canvas canvas, double r, double facing) {
  final ink = Paint()..color = KathaInk.ink;
  canvas.drawPath(
    Path()
      ..moveTo(-r * 1.0, r * 0.06)
      ..cubicTo(-r * 1.1, -r * 0.86, -r * 0.5, -r * 1.16, r * 0.05, -r * 1.12)
      ..cubicTo(r * 0.66, -r * 1.1, r * 1.1, -r * 0.82, r * 1.0, r * 0.06)
      ..lineTo(r * 0.86, -r * 0.2)
      ..cubicTo(
        r * 0.54,
        -r * 0.6,
        -r * 0.1,
        -r * 0.62,
        -facing * r * 0.36,
        -r * 0.5,
      )
      ..cubicTo(-r * 0.66, -r * 0.42, -r * 0.82, -r * 0.24, -r * 0.86, -r * 0.1)
      ..close(),
    ink,
  );
  // The parting.
  canvas.drawLine(
    Offset(-facing * r * 0.36, -r * 1.08),
    Offset(-facing * r * 0.4, -r * 0.6),
    Paint()
      ..color = KathaInk.paper.withValues(alpha: 0.3)
      ..strokeWidth = r * 0.06
      ..strokeCap = StrokeCap.round,
  );
  // The cowlick.
  canvas.drawPath(
    Path()
      ..moveTo(facing * r * 0.2, -r * 1.08)
      ..quadraticBezierTo(
        facing * r * 0.36,
        -r * 1.42,
        facing * r * 0.56,
        -r * 1.3,
      ),
    Paint()
      ..color = KathaInk.ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = r * 0.12
      ..strokeCap = StrokeCap.round,
  );
}

void _drawStripedTee(Canvas canvas, Color skin) {
  canvas.drawRect(const Rect.fromLTRB(-4, -92, 4, -84), Paint()..color = skin);
  final tee = RRect.fromLTRBR(-15, -88, 15, -46, const Radius.circular(7));
  canvas.drawRRect(tee, Paint()..color = KathaInk.paper);
  canvas.save();
  canvas.clipRRect(tee);
  final stripe = Paint()..color = KathaInk.teal;
  for (var y = -84.0; y < -46; y += 7) {
    canvas.drawRect(Rect.fromLTRB(-16, y, 16, y + 3.4), stripe);
  }
  canvas.drawRect(
    const Rect.fromLTRB(6, -90, 16, -44),
    Paint()..color = KathaInk.ink.withValues(alpha: 0.1),
  );
  canvas.restore();
  // The neckband.
  canvas.drawArc(
    const Rect.fromLTRB(-6, -93, 6, -84),
    0.2,
    2.74,
    false,
    Paint()
      ..color = KathaInk.marigold
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6,
  );
}

void _drawShorts(Canvas canvas, Color skin) {
  canvas.drawRect(
    const Rect.fromLTRB(-13, -48, 13, -30),
    Paint()..color = KathaInk.khakiShade,
  );
  canvas.drawLine(
    const Offset(0, -46),
    const Offset(0, -30),
    Paint()
      ..color = KathaInk.ink.withValues(alpha: 0.25)
      ..strokeWidth = 1,
  );
  final leg = Paint()..color = skin;
  canvas.drawRect(const Rect.fromLTRB(-10, -30, -2, -3), leg);
  canvas.drawRect(const Rect.fromLTRB(2, -30, 10, -3), leg);
  // Blue rubber chappals.
  final sole = Paint()..color = Color.lerp(KathaInk.teal, KathaInk.paper, 0.3)!;
  final strap = Paint()..color = KathaInk.teal;
  for (final x in [-12.0, 2.0]) {
    canvas.drawRRect(
      RRect.fromLTRBR(x, -2.4, x + 12, 0.6, const Radius.circular(1.6)),
      sole,
    );
    canvas.drawRect(Rect.fromLTRB(x + 3, -4.2, x + 9, -2.4), strap);
  }
}

/// The spool of kite line in his fist.
void _drawSpool(Canvas canvas, Offset hand) {
  canvas.drawRRect(
    RRect.fromLTRBR(
      hand.dx - 4,
      hand.dy - 1,
      hand.dx + 4,
      hand.dy + 7,
      const Radius.circular(1.4),
    ),
    Paint()..color = KathaInk.brick,
  );
  canvas.drawRect(
    Rect.fromLTRB(hand.dx - 4, hand.dy + 1.6, hand.dx + 4, hand.dy + 4.4),
    Paint()..color = KathaInk.paper.withValues(alpha: 0.8),
  );
}

/// A stack of comics, the top one dog-eared: his idea of medicine.
void _drawComics(Canvas canvas, Offset hand) {
  for (final (i, c) in [
    KathaInk.brick,
    KathaInk.teal,
    KathaInk.marigold,
  ].indexed) {
    canvas.drawRect(
      Rect.fromLTWH(hand.dx - 8 + i * 0.8, hand.dy + 1 - i * 2.4, 16, 3),
      Paint()..color = c,
    );
  }
  canvas.drawPath(
    Path()
      ..moveTo(hand.dx + 6, hand.dy - 4.4)
      ..lineTo(hand.dx + 9.6, hand.dy - 4.4)
      ..lineTo(hand.dx + 9.6, hand.dy - 2)
      ..close(),
    Paint()..color = KathaInk.paper,
  );
}
