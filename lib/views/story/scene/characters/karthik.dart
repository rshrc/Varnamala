import 'dart:ui';

import 'package:flame/components.dart';
import 'package:words625/views/story/scene/characters/shared_parts.dart';
import 'package:words625/views/story/scene/engine/cutout_rig.dart';
import 'package:words625/views/story/scene/engine/face.dart';
import 'package:words625/views/story/scene/engine/story_palette.dart';
import 'package:words625/views/story/scene/engine/limb.dart';
import 'package:words625/views/story/scene/engine/rig_part.dart';

/// What Karthik has in his hand.
enum KarthikCarrying { nothing, tea, phone }

/// Karthik: Riya's teammate, twenty-six, friendly and a merciless tease. A
/// brick-and-paper checked shirt with the sleeves rolled, rectangular
/// glasses, wavy hair he keeps pushing back, an office lanyard, jeans.
///
/// [seated] drops the legs: a cinema seat or a canteen bench hides them.
CutoutRig buildKarthik({
  required String id,
  required Vector2 feet,
  double facing = -1,
  bool seated = false,
  KarthikCarrying carrying = KarthikCarrying.nothing,
}) {
  const headRadius = 13.8;
  final skin = Color.lerp(StoryInk.skinWarm, StoryInk.skinDeep, 0.55)!;
  final face = Face(facing: facing, radius: headRadius, skin: skin);
  final head = RigPart(
    position: Vector2(0, -106),
    priority: 1,
    draw: (canvas, _) => drawHead(
      canvas,
      radius: headRadius,
      skin: skin,
      hair: (canvas, r) => _karthikHair(canvas, r, facing),
      glasses: true,
    ),
  );
  final phone = carrying == KarthikCarrying.phone;
  final near = Limb(
    position: Vector2(facing * 15, -85),
    restAngle: phone ? -facing * 2.2 : -facing * 0.1,
    outward: facing < 0 ? 1 : -1,
    bend: phone ? -facing * 2.05 : -facing * 0.2,
    sleeveLength: 14,
    sleeve: StoryInk.brick,
    cuff: StoryInk.paper,
    skin: skin,
    priority: 3,
    held: phone ? drawPhone : null,
  );
  final far = Limb(
    position: Vector2(-facing * 15, -85),
    restAngle: facing * 0.12,
    outward: facing < 0 ? -1 : 1,
    bend: facing * 0.18,
    sleeveLength: 14,
    sleeve: StoryInk.brick,
    cuff: StoryInk.paper,
    skin: skin,
    priority: 2,
    held: carrying == KarthikCarrying.tea ? drawTeaGlass : null,
  );
  final (left, right) = facing < 0 ? (near, far) : (far, near);
  return CutoutRig(
    actorId: id,
    linkColor: StoryInk.brick,
    position: feet,
    headRadius: headRadius,
    legs: seated
        ? null
        : RigPart(draw: (canvas, _) => _drawKarthikLegs(canvas)),
    torso: RigPart(
      priority: 1,
      draw: (canvas, _) => _drawCheckedShirt(canvas, skin),
    ),
    head: head,
    face: face,
    leftArm: left,
    rightArm: right,
    gestureArm: near,
  );
}

/// Wavy, a little too long on top, falling forward on the side he faces.
void _karthikHair(Canvas canvas, double r, double facing) {
  final ink = Paint()..color = StoryInk.ink;
  canvas.drawPath(
    Path()
      ..moveTo(-r * 1.04, r * 0.08)
      ..cubicTo(-r * 1.2, -r * 0.96, -r * 0.5, -r * 1.42, r * 0.1, -r * 1.34)
      ..cubicTo(r * 0.8, -r * 1.3, r * 1.22, -r * 0.86, r * 1.04, r * 0.08)
      ..lineTo(r * 0.9, -r * 0.24)
      ..quadraticBezierTo(r * 0.4, -r * 0.62, -r * 0.1, -r * 0.58)
      ..quadraticBezierTo(-r * 0.6, -r * 0.6, -r * 0.9, -r * 0.2)
      ..close(),
    ink,
  );
  // The wave that falls forward.
  canvas.drawPath(
    Path()
      ..moveTo(facing * r * 0.1, -r * 0.9)
      ..quadraticBezierTo(
        facing * r * 0.7,
        -r * 0.84,
        facing * r * 0.72,
        -r * 0.42,
      )
      ..quadraticBezierTo(
        facing * r * 0.5,
        -r * 0.66,
        facing * r * 0.06,
        -r * 0.62,
      )
      ..close(),
    ink,
  );
  canvas.drawPath(
    Path()
      ..moveTo(-facing * r * 0.5, -r * 1.16)
      ..quadraticBezierTo(0, -r * 1.3, facing * r * 0.5, -r * 1.12),
    Paint()
      ..color = StoryInk.paper.withValues(alpha: 0.2)
      ..style = PaintingStyle.stroke
      ..strokeWidth = r * 0.1
      ..strokeCap = StrokeCap.round,
  );
}

void _drawCheckedShirt(Canvas canvas, Color skin) {
  canvas.drawRect(const Rect.fromLTRB(-4, -96, 4, -86), Paint()..color = skin);
  final shirt = Path()
    ..moveTo(-11, -90)
    ..quadraticBezierTo(-18, -89, -18.5, -82)
    ..lineTo(-14.5, -45)
    ..quadraticBezierTo(0, -42, 14.5, -45)
    ..lineTo(18.5, -82)
    ..quadraticBezierTo(18, -89, 11, -90)
    ..close();
  canvas.drawPath(shirt, Paint()..color = StoryInk.paper);
  canvas.save();
  canvas.clipPath(shirt);
  final check = Paint()..color = StoryInk.brick.withValues(alpha: 0.75);
  for (var x = -18.0; x < 19; x += 6) {
    canvas.drawRect(Rect.fromLTWH(x, -92, 2.4, 50), check);
  }
  for (var y = -90.0; y < -42; y += 6) {
    canvas.drawRect(Rect.fromLTWH(-19, y, 38, 2.4), check);
  }
  canvas.drawRect(
    const Rect.fromLTRB(-19, -92, -9, -40),
    Paint()..color = StoryInk.ink.withValues(alpha: 0.1),
  );
  canvas.restore();
  canvas.drawPath(
    Path()
      ..moveTo(-5.4, -90)
      ..lineTo(0, -81)
      ..lineTo(5.4, -90)
      ..close(),
    Paint()..color = skin,
  );
  // The lanyard and the ID card, flipped the wrong way round, as always.
  canvas.drawPath(
    Path()
      ..moveTo(-5, -89)
      ..lineTo(-1, -66)
      ..lineTo(1, -66)
      ..lineTo(5, -89),
    Paint()
      ..color = StoryInk.marigold
      ..strokeWidth = 1.2
      ..style = PaintingStyle.stroke,
  );
  canvas.drawRRect(
    RRect.fromLTRBR(-4, -66, 4, -56, const Radius.circular(1.2)),
    Paint()..color = StoryInk.ink.withValues(alpha: 0.75),
  );
}

void _drawKarthikLegs(Canvas canvas) {
  final denim = Paint()
    ..color = Color.lerp(StoryInk.denim, StoryInk.ink, 0.25)!;
  for (final (l, r) in [(-12.0, -1.0), (1.0, 12.0)]) {
    canvas.drawPath(
      Path()
        ..moveTo(l, -46)
        ..lineTo(r, -46)
        ..lineTo(r - 1.4, -4)
        ..lineTo(l + 1.4, -4)
        ..close(),
      denim,
    );
  }
  final shoe = Paint()..color = StoryInk.ink;
  for (final x in [-11.5, 2.0]) {
    canvas.drawRRect(
      RRect.fromLTRBR(x, -4.6, x + 13, 0.6, const Radius.circular(2.4)),
      shoe,
    );
    canvas.drawRect(
      Rect.fromLTRB(x + 0.6, -0.4, x + 12.4, 0.8),
      Paint()..color = StoryInk.paper,
    );
  }
}
