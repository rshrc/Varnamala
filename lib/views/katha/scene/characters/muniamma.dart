import 'dart:ui';

import 'package:flame/components.dart';
import 'package:words625/views/katha/scene/characters/shared_parts.dart';
import 'package:words625/views/katha/scene/engine/cutout_rig.dart';
import 'package:words625/views/katha/scene/engine/face.dart';
import 'package:words625/views/katha/scene/engine/katha_palette.dart';
import 'package:words625/views/katha/scene/engine/limb.dart';
import 'package:words625/views/katha/scene/engine/rig_part.dart';

/// Muniamma: the vegetable seller at the corner, fifties, loud, kind, and
/// never wrong about a price. Sitting on her mat behind her heaps, so only
/// her upper body shows: a marigold saree with a brick border, a string of
/// jasmine round her bun, a nose stud, and green glass bangles to the elbow.
/// She holds out a tomato for inspection.
CutoutRig buildMuniamma({
  required String id,
  required Vector2 seat,
  double facing = 1,
}) {
  const headRadius = 13.6;
  final skin = Color.lerp(KathaInk.skinDeep, KathaInk.ink, 0.08)!;
  final face = Face(
    facing: facing,
    radius: headRadius,
    skin: skin,
    mouthDrop: 1.4,
    browWeight: 2,
  );
  final head = RigPart(
    position: Vector2(0, -49),
    priority: 1,
    draw: (canvas, _) => drawHead(
      canvas,
      radius: headRadius,
      skin: skin,
      hair: (canvas, r) => _muniammaHair(canvas, r, facing),
      bindi: true,
    ),
  );
  final bangle = Color.lerp(KathaInk.leaf, KathaInk.paper, 0.15)!;
  final near = Limb(
    position: Vector2(facing * 14, -30),
    restAngle: -facing * 0.9,
    outward: facing < 0 ? 1 : -1,
    bend: -facing * 0.6,
    upper: 15,
    fore: 15,
    sleeveLength: 8,
    sleeve: KathaInk.brick,
    cuff: bangle,
    skin: skin,
    priority: 3,
    held: _drawTomato,
  );
  final far = Limb(
    position: Vector2(-facing * 14, -30),
    restAngle: facing * 0.3,
    outward: facing < 0 ? -1 : 1,
    bend: facing * 0.4,
    upper: 15,
    fore: 15,
    sleeveLength: 8,
    sleeve: KathaInk.brick,
    cuff: bangle,
    skin: skin,
    priority: 0,
  );
  final (left, right) = facing < 0 ? (near, far) : (far, near);
  return CutoutRig(
    actorId: id,
    linkColor: KathaInk.marigoldShade,
    position: seat,
    headRadius: headRadius,
    legs: null,
    torso: RigPart(
      priority: 1,
      draw: (canvas, _) => _drawSeatedSaree(canvas, skin, facing),
    ),
    head: head,
    face: face,
    leftArm: left,
    rightArm: right,
    gestureArm: near,
  );
}

/// Oiled and parted, pulled into a big bun at the back, a string of jasmine
/// wound round it, and a gold stud in the nose.
void _muniammaHair(Canvas canvas, double r, double facing) {
  final ink = Paint()..color = KathaInk.ink;
  canvas.drawCircle(Offset(-facing * r * 0.86, -r * 0.3), r * 0.5, ink);
  final jasmine = Paint()..color = const Color(0xFFFFFFFF);
  for (var i = 0; i < 7; i++) {
    final t = i / 6;
    canvas.drawCircle(
      Offset(-facing * r * (0.5 + 0.7 * t), -r * (0.74 - 0.8 * t)),
      r * 0.12,
      jasmine,
    );
  }
  canvas.drawPath(
    Path()
      ..moveTo(-r * 1.02, r * 0.14)
      ..cubicTo(-r * 1.12, -r * 0.9, -r * 0.42, -r * 1.2, 0, -r * 1.16)
      ..cubicTo(r * 0.42, -r * 1.2, r * 1.12, -r * 0.9, r * 1.02, r * 0.14)
      ..lineTo(r * 0.86, -r * 0.3)
      ..quadraticBezierTo(r * 0.5, -r * 0.84, 0, -r * 0.82)
      ..quadraticBezierTo(-r * 0.5, -r * 0.84, -r * 0.86, -r * 0.3)
      ..close(),
    ink,
  );
  canvas.drawLine(
    Offset(0, -r * 1.14),
    Offset(0, -r * 0.84),
    Paint()
      ..color = KathaInk.brick
      ..strokeWidth = r * 0.07,
  );
  // The nose stud, on the side she faces.
  canvas.drawCircle(
    Offset(facing * r * 0.28, r * 0.36),
    r * 0.07,
    Paint()..color = KathaInk.marigold,
  );
}

void _drawSeatedSaree(Canvas canvas, Color skin, double facing) {
  canvas.drawRect(const Rect.fromLTRB(-4, -39, 4, -31), Paint()..color = skin);
  final saree = KathaInk.marigold;
  final body = Path()
    ..moveTo(-10, -34)
    ..quadraticBezierTo(-17, -33, -17.5, -26)
    ..quadraticBezierTo(-21, -6, -20, 6)
    ..lineTo(20, 6)
    ..quadraticBezierTo(21, -6, 17.5, -26)
    ..quadraticBezierTo(17, -33, 10, -34)
    ..close();
  canvas.drawPath(body, Paint()..color = saree);
  canvas.save();
  canvas.clipPath(body);
  canvas.drawRect(
    Rect.fromLTRB(facing > 0 ? -21 : 9, -36, facing > 0 ? -9 : 21, 8),
    Paint()..color = KathaInk.ink.withValues(alpha: 0.12),
  );
  canvas.restore();
  // The pallu tucked in at the waist, its border running over the shoulder.
  final border = Paint()
    ..color = KathaInk.brick
    ..strokeWidth = 3
    ..strokeCap = StrokeCap.round;
  canvas.drawLine(Offset(-facing * 10, -34), Offset(facing * 14, 2), border);
  canvas.drawPath(
    Path()
      ..moveTo(-5, -34)
      ..quadraticBezierTo(0, -27, 5, -34)
      ..close(),
    Paint()..color = skin,
  );
}

/// A ripe tomato held up between finger and thumb: look, look how red.
void _drawTomato(Canvas canvas, Offset hand) {
  canvas.drawCircle(
    hand.translate(0, -4),
    4.4,
    Paint()..color = KathaInk.brick,
  );
  canvas.drawCircle(
    hand.translate(-1.4, -5.4),
    1.1,
    Paint()..color = KathaInk.paper.withValues(alpha: 0.5),
  );
  canvas.drawLine(
    hand.translate(0, -8.4),
    hand.translate(1.6, -10),
    Paint()
      ..color = KathaInk.leaf
      ..strokeWidth = 1.4,
  );
}
