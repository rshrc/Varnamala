import 'dart:ui';

import 'package:flame/components.dart';
import 'package:words625/views/story/scene/characters/shared_parts.dart';
import 'package:words625/views/story/scene/engine/cutout_rig.dart';
import 'package:words625/views/story/scene/engine/face.dart';
import 'package:words625/views/story/scene/engine/story_palette.dart';
import 'package:words625/views/story/scene/engine/limb.dart';
import 'package:words625/views/story/scene/engine/rig_part.dart';

/// The PG manager: fifties, has seen a hundred tenants come and go. A white
/// veshti with a thin marigold border, a cream half-sleeve shirt, reading
/// glasses low on the nose, the room register under one arm. Balding, grey
/// at the sides.
///
/// [broker] draws the house broker of episode 2 on the same body: dark hair
/// oiled back, no glasses, a loud marigold shirt, a gold chain, and a phone
/// that never leaves his hand.
CutoutRig buildManager({
  required String id,
  required Vector2 feet,
  double facing = -1,
  bool broker = false,
}) {
  const headRadius = 13.5;
  const skin = StoryInk.skinDeep;
  final face = Face(
    facing: facing,
    radius: headRadius,
    skin: skin,
    browWeight: 2.1,
  );
  final head = RigPart(
    position: Vector2(0, -106),
    priority: 1,
    draw: (canvas, _) => drawHead(
      canvas,
      radius: headRadius,
      skin: skin,
      hair: broker ? _brokerHair : _managerHair,
      moustache: true,
      glasses: !broker,
    ),
  );
  final shirt = broker
      ? StoryInk.marigold
      : Color.lerp(StoryInk.paper, StoryInk.marigold, 0.16)!;
  final cuff = Color.lerp(shirt, StoryInk.ink, 0.1)!;
  // The register is under the arm away from the one he points with.
  final registerLeft = facing < 0;
  final leftArm = Limb(
    position: Vector2(-15, -86),
    restAngle: registerLeft ? 0.5 : 0.1,
    outward: 1,
    bend: registerLeft ? -1.5 : -0.16,
    sleeveLength: 11,
    sleeve: shirt,
    cuff: cuff,
    skin: skin,
    priority: 2,
    held: registerLeft ? (broker ? drawPhone : _drawRegister) : null,
  );
  final rightArm = Limb(
    position: Vector2(15, -86),
    restAngle: registerLeft ? -0.1 : -0.5,
    outward: -1,
    bend: registerLeft ? 0.16 : 1.5,
    sleeveLength: 11,
    sleeve: shirt,
    cuff: cuff,
    skin: skin,
    priority: 3,
    held: registerLeft ? null : (broker ? drawPhone : _drawRegister),
  );
  return CutoutRig(
    actorId: id,
    linkColor: StoryInk.marigoldShade,
    position: feet,
    headRadius: headRadius,
    legs: RigPart(draw: (canvas, _) => _drawVeshti(canvas)),
    torso: RigPart(
      priority: 1,
      draw: (canvas, _) => _drawShirt(canvas, shirt, chain: broker),
    ),
    head: head,
    face: face,
    leftArm: leftArm,
    rightArm: rightArm,
    gestureArm: registerLeft ? rightArm : leftArm,
  );
}

/// Bald on top, a fringe of grey-black round the sides and back.
void _managerHair(Canvas canvas, double r) {
  final hair = Paint()..color = Color.lerp(StoryInk.ink, StoryInk.paper, 0.18)!;
  for (final side in [-1.0, 1.0]) {
    canvas.drawPath(
      Path()
        ..moveTo(side * r * 1.02, r * 0.2)
        ..quadraticBezierTo(
          side * r * 1.12,
          -r * 0.5,
          side * r * 0.72,
          -r * 0.82,
        )
        ..lineTo(side * r * 0.62, -r * 0.64)
        ..quadraticBezierTo(side * r * 0.9, -r * 0.3, side * r * 0.86, r * 0.18)
        ..close(),
      hair,
    );
  }
  // Grey at the temples.
  final grey = Paint()..color = StoryInk.paper.withValues(alpha: 0.5);
  for (final side in [-1.0, 1.0]) {
    canvas.drawRect(
      Rect.fromLTWH(
        side < 0 ? -r * 1.04 : r * 0.88,
        -r * 0.24,
        r * 0.16,
        r * 0.36,
      ),
      grey,
    );
  }
  // The shine on the dome.
  canvas.drawArc(
    Rect.fromCircle(center: Offset(-r * 0.2, -r * 0.5), radius: r * 0.5),
    3.6,
    1.1,
    false,
    Paint()
      ..color = StoryInk.paper.withValues(alpha: 0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = r * 0.1
      ..strokeCap = StrokeCap.round,
  );
}

void _drawShirt(Canvas canvas, Color shirt, {bool chain = false}) {
  const skin = StoryInk.skinDeep;
  canvas.drawRect(const Rect.fromLTRB(-4, -95, 4, -87), Paint()..color = skin);
  // A comfortable middle.
  final body = Path()
    ..moveTo(-11, -91)
    ..quadraticBezierTo(-18, -90, -18.5, -83)
    ..quadraticBezierTo(-21, -62, -16, -44)
    ..lineTo(16, -44)
    ..quadraticBezierTo(21, -62, 18.5, -83)
    ..quadraticBezierTo(18, -90, 11, -91)
    ..close();
  canvas.drawPath(body, Paint()..color = shirt);
  canvas.save();
  canvas.clipPath(body);
  canvas.drawRect(
    const Rect.fromLTRB(9, -92, 22, -40),
    Paint()..color = StoryInk.ink.withValues(alpha: 0.1),
  );
  canvas.restore();
  canvas.drawPath(
    Path()
      ..moveTo(-5, -91)
      ..lineTo(0, -83)
      ..lineTo(5, -91)
      ..close(),
    Paint()..color = skin,
  );
  final seam = Paint()
    ..color = StoryInk.ink.withValues(alpha: 0.25)
    ..strokeWidth = 1;
  canvas.drawLine(const Offset(0, -83), const Offset(0, -45), seam);
  for (final y in [-76.0, -66.0, -56.0]) {
    canvas.drawCircle(Offset(0, y), 1, Paint()..color = StoryInk.marigoldShade);
  }
  if (chain) {
    // The gold chain, outside the collar where it can be seen.
    canvas.drawArc(
      const Rect.fromLTRB(-7, -95, 7, -80),
      0.25,
      2.64,
      false,
      Paint()
        ..color = StoryInk.marigoldShade
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );
    return;
  }
  // A pen clipped to the pocket.
  canvas.drawRRect(
    RRect.fromLTRBR(-13, -78, -5.5, -70, const Radius.circular(1)),
    Paint()
      ..color = StoryInk.ink.withValues(alpha: 0.22)
      ..style = PaintingStyle.stroke,
  );
  canvas.drawRect(
    const Rect.fromLTRB(-10.6, -81, -9.4, -73),
    Paint()..color = StoryInk.teal,
  );
}

/// A white veshti to the ankle, a thin marigold border at the hem and down
/// the front fold, and leather chappals.
void _drawVeshti(Canvas canvas) {
  final cloth = Color.lerp(StoryInk.paper, const Color(0xFFFFFFFF), 0.6)!;
  canvas.drawPath(
    Path()
      ..moveTo(-16, -46)
      ..lineTo(16, -46)
      ..lineTo(15, -4)
      ..lineTo(-15, -4)
      ..close(),
    Paint()..color = cloth,
  );
  // The fold where it is tucked, falling down the front.
  final fold = Paint()
    ..color = StoryInk.ink.withValues(alpha: 0.12)
    ..strokeWidth = 1.1;
  canvas.drawLine(const Offset(-3, -45), const Offset(-1, -6), fold);
  canvas.drawLine(const Offset(5, -44), const Offset(6, -6), fold);
  final border = Paint()
    ..color = StoryInk.marigold
    ..strokeWidth = 1.8;
  canvas.drawLine(const Offset(-15, -5.4), const Offset(15, -5.4), border);
  canvas.drawLine(
    const Offset(-1, -40),
    const Offset(-1, -6),
    border..strokeWidth = 1.2,
  );
  // The waist, rolled.
  canvas.drawRect(
    const Rect.fromLTRB(-16, -47, 16, -43.6),
    Paint()..color = Color.lerp(cloth, StoryInk.ink, 0.08)!,
  );
  final sole = Paint()..color = StoryInk.brickShade;
  for (final x in [-13.0, 1.0]) {
    canvas.drawOval(
      Rect.fromLTRB(x + 1, -5, x + 11, -0.6),
      Paint()..color = StoryInk.skinDeep,
    );
    canvas.drawRRect(
      RRect.fromLTRBR(x, -1.4, x + 12.5, 0.8, const Radius.circular(1.2)),
      sole,
    );
    canvas.drawRect(
      Rect.fromLTRB(x + 3, -3.8, x + 9, -2.4),
      Paint()..color = StoryInk.brick,
    );
  }
}

/// The room register: a long cloth-bound ledger, held against his side.
void _drawRegister(Canvas canvas, Offset hand) {
  final book = RRect.fromLTRBR(
    hand.dx - 4,
    hand.dy - 16,
    hand.dx + 4,
    hand.dy + 6,
    const Radius.circular(1.2),
  );
  canvas.drawRRect(book, Paint()..color = StoryInk.brickShade);
  canvas.drawRect(
    Rect.fromLTRB(hand.dx - 4, hand.dy - 14, hand.dx - 1.6, hand.dy + 4),
    Paint()..color = StoryInk.paper.withValues(alpha: 0.75),
  );
  canvas.drawRect(
    Rect.fromLTRB(hand.dx - 4, hand.dy - 6, hand.dx + 4, hand.dy - 4),
    Paint()..color = StoryInk.marigold,
  );
}

/// The broker's hair: thick, black, oiled back off the forehead.
void _brokerHair(Canvas canvas, double r) {
  canvas.drawPath(
    Path()
      ..moveTo(-r * 1.02, r * 0.16)
      ..cubicTo(-r * 1.14, -r * 0.94, -r * 0.46, -r * 1.3, r * 0.06, -r * 1.24)
      ..cubicTo(r * 0.7, -r * 1.2, r * 1.14, -r * 0.86, r * 1.02, r * 0.16)
      ..lineTo(r * 0.88, -r * 0.3)
      ..quadraticBezierTo(r * 0.2, -r * 0.92, -r * 0.88, -r * 0.3)
      ..close(),
    Paint()..color = StoryInk.ink,
  );
  canvas.drawArc(
    Rect.fromCircle(center: Offset(0, -r * 0.3), radius: r * 0.82),
    3.5,
    1.6,
    false,
    Paint()
      ..color = StoryInk.paper.withValues(alpha: 0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = r * 0.08,
  );
}
