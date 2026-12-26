import 'dart:ui';

import 'package:flame/components.dart';
import 'package:words625/views/story/scene/characters/shared_parts.dart';
import 'package:words625/views/story/scene/engine/cutout_rig.dart';
import 'package:words625/views/story/scene/engine/face.dart';
import 'package:words625/views/story/scene/engine/story_palette.dart';
import 'package:words625/views/story/scene/engine/limb.dart';
import 'package:words625/views/story/scene/engine/rig_part.dart';

/// What Riya has in her hand.
enum RiyaCarrying {
  /// Her cabin trolley, pulled by its handle, wheels on the ground.
  trolley,
  phone,
  nothing,

  /// A steel tumbler of filter coffee.
  tea,

  /// Kolam powder, trickling from her fingers: her first kolam.
  kolamPowder,
}

/// Riya: twenty-four, from Indore, first job, first time this far from home.
/// A leaf-green kurta with a marigold block print, a teal dupatta over one
/// shoulder, open hair to the shoulders, and a sling bag across her.
///
/// [seated] drops the legs, for the back of an auto. The thing she carries
/// rides in the hand away from the one she gestures with, so a wave never
/// swings her luggage about.
CutoutRig buildRiya({
  required String id,
  required Vector2 feet,
  double facing = 1,
  bool seated = false,
  RiyaCarrying carrying = RiyaCarrying.trolley,
}) {
  const headRadius = 13.5;
  final skin = riyaSkin;
  final face = Face(facing: facing, radius: headRadius, skin: skin);
  final head = RigPart(
    position: Vector2(0, -103),
    priority: 1,
    draw: (canvas, _) => drawHead(
      canvas,
      radius: headRadius,
      skin: skin,
      hair: (canvas, r) => _riyaHair(canvas, r, facing),
    ),
  );
  final phone = carrying == RiyaCarrying.phone;
  // The phone goes to the ear on the side she faces; the trolley rides in
  // the other hand.
  final phoneLeft = phone && facing < 0;
  final phoneRight = phone && facing >= 0;
  // The trolley, a tumbler or the powder ride in the hand she does not
  // gesture with.
  final carried = switch (carrying) {
    RiyaCarrying.trolley => _drawTrolley,
    RiyaCarrying.tea => drawTeaGlass,
    RiyaCarrying.kolamPowder => _drawPowder,
    _ => null,
  };
  final trolleyLeft = carried != null && facing >= 0;
  final trolleyRight = carried != null && facing < 0;
  final bangle = Color.lerp(StoryInk.marigold, StoryInk.paper, 0.2)!;
  final leftArm = Limb(
    position: Vector2(-13.5, -83),
    restAngle: phoneLeft ? 2.2 : (trolleyLeft ? 0.22 : 0.08),
    outward: 1,
    bend: phoneLeft ? 2.05 : -0.14,
    upper: 18,
    fore: 17,
    sleeveLength: 16,
    sleeve: StoryInk.leaf,
    cuff: bangle,
    skin: skin,
    priority: 2,
    held: phoneLeft ? drawPhone : (trolleyLeft ? carried : null),
  );
  final rightArm = Limb(
    position: Vector2(13.5, -83),
    restAngle: phoneRight ? -2.2 : (trolleyRight ? -0.22 : -0.08),
    outward: -1,
    bend: phoneRight ? -2.05 : 0.14,
    upper: 18,
    fore: 17,
    sleeveLength: 16,
    sleeve: StoryInk.leaf,
    cuff: bangle,
    skin: skin,
    priority: 3,
    held: phoneRight ? drawPhone : (trolleyRight ? carried : null),
  );
  return CutoutRig(
    actorId: id,
    linkColor: StoryInk.leafShade,
    position: feet,
    headRadius: headRadius,
    legs: seated ? null : RigPart(draw: (canvas, _) => _drawRiyaLegs(canvas)),
    torso: RigPart(
      priority: 1,
      draw: (canvas, _) => _drawKurta(canvas, facing),
    ),
    head: head,
    face: face,
    leftArm: leftArm,
    rightArm: rightArm,
    // She talks with the free hand.
    gestureArm: facing > 0 ? rightArm : leftArm,
  );
}

/// A shade lighter than the warm skin of the Bengaluru cast: she is from
/// the north, and should not read as anyone else at a glance.
final Color riyaSkin = Color.lerp(StoryInk.skinWarm, StoryInk.paper, 0.12)!;

/// Open hair to the shoulders, parted in the middle, tucked behind the ear
/// on the side she faces, with a small marigold clip.
void _riyaHair(Canvas canvas, double r, double facing) {
  final ink = Paint()..color = StoryInk.ink;
  // The hair behind and below the head, falling to the shoulders. The far
  // side hangs longer; the near side is tucked back.
  for (final side in [-1.0, 1.0]) {
    final near = side == facing;
    final drop = near ? r * 1.15 : r * 1.75;
    canvas.drawPath(
      Path()
        ..moveTo(side * r * 0.62, -r * 0.7)
        ..quadraticBezierTo(side * r * 1.32, -r * 0.2, side * r * 1.2, drop)
        ..quadraticBezierTo(
          side * r * 1.0,
          drop + r * 0.18,
          side * r * 0.86,
          drop - r * 0.1,
        )
        ..quadraticBezierTo(side * r * 0.98, r * 0.1, side * r * 0.86, -r * 0.1)
        ..close(),
      ink,
    );
  }
  // The crown, with a centre parting.
  canvas.drawPath(
    Path()
      ..moveTo(-r * 1.02, r * 0.14)
      ..cubicTo(-r * 1.12, -r * 0.92, -r * 0.5, -r * 1.24, 0, -r * 1.18)
      ..cubicTo(r * 0.5, -r * 1.24, r * 1.12, -r * 0.92, r * 1.02, r * 0.14)
      ..lineTo(r * 0.88, -r * 0.08)
      ..cubicTo(r * 0.7, -r * 0.62, r * 0.32, -r * 0.82, r * 0.04, -r * 0.86)
      ..lineTo(-r * 0.04, -r * 0.86)
      ..cubicTo(-r * 0.32, -r * 0.82, -r * 0.7, -r * 0.62, -r * 0.88, -r * 0.08)
      ..close(),
    ink,
  );
  // The parting itself, catching the light.
  canvas.drawLine(
    Offset(0, -r * 1.16),
    Offset(0, -r * 0.88),
    Paint()
      ..color = StoryInk.paper.withValues(alpha: 0.28)
      ..strokeWidth = r * 0.07
      ..strokeCap = StrokeCap.round,
  );
  // A lock catching the light on the far side.
  canvas.drawPath(
    Path()
      ..moveTo(-facing * r * 0.3, -r * 1.06)
      ..quadraticBezierTo(
        -facing * r * 0.9,
        -r * 0.8,
        -facing * r * 1.06,
        -r * 0.1,
      ),
    Paint()
      ..color = StoryInk.paper.withValues(alpha: 0.18)
      ..style = PaintingStyle.stroke
      ..strokeWidth = r * 0.1
      ..strokeCap = StrokeCap.round,
  );
  // The clip, above the tucked ear.
  canvas.drawRRect(
    RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(facing * r * 0.7, -r * 0.62),
        width: r * 0.42,
        height: r * 0.16,
      ),
      Radius.circular(r * 0.08),
    ),
    Paint()..color = StoryInk.marigold,
  );
  // A small stud in the tucked ear.
  canvas.drawCircle(
    Offset(facing * r * 0.98, r * 0.42),
    r * 0.09,
    Paint()..color = StoryInk.marigold,
  );
}

void _drawKurta(Canvas canvas, double facing) {
  final skin = riyaSkin;
  canvas.drawRect(const Rect.fromLTRB(-4, -92, 4, -83), Paint()..color = skin);
  canvas.drawOval(
    const Rect.fromLTRB(-4, -91, 4, -86.5),
    Paint()..color = Color.lerp(skin, StoryInk.ink, 0.2)!,
  );
  // A straight kurta to the knee, slit at the sides.
  final kurta = Path()
    ..moveTo(-10, -88)
    ..quadraticBezierTo(-17, -87, -17, -79)
    ..lineTo(-15, -54)
    ..lineTo(-17, -30)
    ..lineTo(17, -30)
    ..lineTo(15, -54)
    ..lineTo(17, -79)
    ..quadraticBezierTo(17, -87, 10, -88)
    ..close();
  canvas.drawPath(kurta, Paint()..color = StoryInk.leaf);
  canvas.save();
  canvas.clipPath(kurta);
  // The side away from the light.
  canvas.drawRect(
    Rect.fromLTRB(facing > 0 ? -18 : 8, -90, facing > 0 ? -8 : 18, -28),
    Paint()..color = StoryInk.ink.withValues(alpha: 0.12),
  );
  // Block-printed buttis, in rows that do not line up.
  final butti = Paint()..color = StoryInk.marigold.withValues(alpha: 0.85);
  for (var row = 0; row < 6; row++) {
    for (var col = 0; col < 4; col++) {
      final x = -12.5 + col * 8.0 + (row.isOdd ? 4 : 0);
      final y = -80.0 + row * 8.4;
      canvas.drawCircle(Offset(x, y), 0.95, butti);
    }
  }
  canvas.restore();
  // Side slits, and a hem border.
  final line = Paint()
    ..color = StoryInk.leafShade
    ..strokeWidth = 1
    ..style = PaintingStyle.stroke;
  canvas.drawLine(const Offset(-15.6, -46), const Offset(-16.6, -30.5), line);
  canvas.drawLine(const Offset(15.6, -46), const Offset(16.6, -30.5), line);
  canvas.drawLine(
    const Offset(-17, -31.6),
    const Offset(17, -31.6),
    Paint()
      ..color = StoryInk.marigold
      ..strokeWidth = 1.4,
  );
  // A round neck with a marigold piping.
  canvas.drawPath(
    Path()
      ..moveTo(-5.5, -88)
      ..quadraticBezierTo(0, -80, 5.5, -88)
      ..close(),
    Paint()..color = skin,
  );
  canvas.drawPath(
    Path()
      ..moveTo(-6, -88)
      ..quadraticBezierTo(0, -79, 6, -88),
    Paint()
      ..color = StoryInk.marigold
      ..strokeWidth = 1.3
      ..style = PaintingStyle.stroke,
  );
  // The sling bag's strap, across her from the far shoulder to the near hip,
  // and the bag riding there.
  final strap = Paint()
    ..color = StoryInk.brickShade
    ..strokeWidth = 1.8
    ..strokeCap = StrokeCap.round;
  canvas.drawLine(Offset(-facing * 11, -87), Offset(facing * 12, -50), strap);
  canvas.drawRRect(
    RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(facing * 12, -46), width: 11, height: 9),
      const Radius.circular(2.2),
    ),
    Paint()..color = StoryInk.brick,
  );
  canvas.drawLine(
    Offset(facing * 7.4, -48.6),
    Offset(facing * 16.6, -48.6),
    Paint()
      ..color = StoryInk.brickShade
      ..strokeWidth = 1,
  );
  // The dupatta: over the near shoulder, falling straight down the front,
  // a marigold border at its edge.
  final dupatta = Path()
    ..moveTo(facing * 4, -89)
    ..quadraticBezierTo(facing * 12, -91, facing * 17.5, -84)
    ..lineTo(facing * 16.5, -44)
    ..quadraticBezierTo(facing * 12, -41, facing * 8.5, -44)
    ..lineTo(facing * 9, -78)
    ..quadraticBezierTo(facing * 7, -85, facing * 4, -89)
    ..close();
  canvas.drawPath(dupatta, Paint()..color = StoryInk.teal);
  canvas.drawLine(
    Offset(facing * 8.8, -78),
    Offset(facing * 8.5, -44),
    Paint()
      ..color = StoryInk.marigold
      ..strokeWidth = 1.2,
  );
  canvas.drawLine(
    Offset(facing * 8.5, -44.6),
    Offset(facing * 16.5, -44.6),
    Paint()
      ..color = StoryInk.marigold
      ..strokeWidth = 1.2,
  );
}

/// Jeans under the kurta, and kolhapuri sandals.
void _drawRiyaLegs(Canvas canvas) {
  final denim = Paint()..color = StoryInk.denim;
  for (final (left, right) in [(-10.5, -1.2), (1.2, 10.5)]) {
    canvas.drawPath(
      Path()
        ..moveTo(left, -34)
        ..lineTo(right, -34)
        ..lineTo(right - 1.2, -4)
        ..lineTo(left + 1.2, -4)
        ..close(),
      denim,
    );
  }
  final sole = Paint()..color = StoryInk.brickShade;
  final strap = Paint()..color = StoryInk.marigoldShade;
  for (final foot in [-11.0, 1.6]) {
    canvas.drawOval(
      Rect.fromLTRB(foot + 1, -5.6, foot + 11, -0.6),
      Paint()..color = riyaSkin,
    );
    canvas.drawRRect(
      RRect.fromLTRBR(foot, -1.4, foot + 12.5, 0.8, const Radius.circular(1.2)),
      sole,
    );
    canvas.drawRect(Rect.fromLTRB(foot + 3, -4.4, foot + 9, -2.6), strap);
  }
}

/// The cabin trolley: handle up to her hand, wheels on the ground. Teal hard
/// shell, ribbed, an airline tag on the handle.
void _drawTrolley(Canvas canvas, Offset hand) {
  final rod = Paint()
    ..color = Color.lerp(StoryInk.paper, StoryInk.ink, 0.45)!
    ..strokeWidth = 1.4;
  final top = hand.dy + 15;
  canvas.drawLine(hand.translate(-2.6, 1), Offset(hand.dx - 2.6, top), rod);
  canvas.drawLine(hand.translate(2.6, 1), Offset(hand.dx + 2.6, top), rod);
  canvas.drawRRect(
    RRect.fromLTRBR(
      hand.dx - 4.6,
      hand.dy - 1.4,
      hand.dx + 4.6,
      hand.dy + 1.8,
      const Radius.circular(1.4),
    ),
    Paint()..color = StoryInk.ink,
  );
  final shell = RRect.fromLTRBR(
    hand.dx - 11,
    top,
    hand.dx + 11,
    top + 30,
    const Radius.circular(3.4),
  );
  canvas.drawRRect(shell, Paint()..color = StoryInk.teal);
  canvas.save();
  canvas.clipRRect(shell);
  final rib = Paint()
    ..color = StoryInk.ink.withValues(alpha: 0.16)
    ..strokeWidth = 1.4;
  for (final x in [-5.5, 0.0, 5.5]) {
    canvas.drawLine(
      Offset(hand.dx + x, top + 3),
      Offset(hand.dx + x, top + 27),
      rib,
    );
  }
  canvas.drawRect(
    Rect.fromLTRB(hand.dx + 6, top, hand.dx + 11, top + 30),
    Paint()..color = StoryInk.ink.withValues(alpha: 0.14),
  );
  canvas.restore();
  final wheel = Paint()..color = StoryInk.ink;
  canvas.drawCircle(Offset(hand.dx - 7.5, top + 32), 2.2, wheel);
  canvas.drawCircle(Offset(hand.dx + 7.5, top + 32), 2.2, wheel);
  // The airline tag, swinging off the handle.
  canvas.drawRRect(
    RRect.fromLTRBR(
      hand.dx + 3.4,
      hand.dy + 3,
      hand.dx + 7.4,
      hand.dy + 9,
      const Radius.circular(1),
    ),
    Paint()..color = StoryInk.marigold,
  );
}

/// Rice-flour powder trickling from her pinched fingers.
void _drawPowder(Canvas canvas, Offset hand) {
  final powder = Paint()
    ..color = const Color(0xFFFFFFFF).withValues(alpha: 0.9);
  for (var i = 0; i < 5; i++) {
    canvas.drawCircle(
      Offset(hand.dx + (i.isEven ? 0.6 : -0.6), hand.dy + 5 + i * 3.2),
      0.9,
      powder,
    );
  }
}
