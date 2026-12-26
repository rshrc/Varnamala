import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:words625/views/story/scene/characters/shared_parts.dart';
import 'package:words625/views/story/scene/engine/cutout_rig.dart';
import 'package:words625/views/story/scene/engine/face.dart';
import 'package:words625/views/story/scene/engine/story_palette.dart';
import 'package:words625/views/story/scene/engine/limb.dart';
import 'package:words625/views/story/scene/engine/rig_part.dart';

/// What Lakshmi aunty has in her hand.
enum LakshmiCarrying {
  nothing,

  /// A steel tumbler and davara of filter coffee, held out.
  coffee,

  /// A steel bowl of rasam, held in both senses: carefully.
  rasam,

  /// The tin of kolam powder, pinched between finger and thumb.
  kolamPowder,

  /// Her phone, for Arun's call from America.
  phone,
}

/// Lakshmi aunty: sixties, a widow, Riya's landlady downstairs. A cotton
/// saree in a deep leaf green with a thin marigold border, the pallu over
/// her left shoulder; grey hair in a tight knot; reading glasses on a chain,
/// pushed up or down depending on how much she approves of you. A thin line
/// of vibhuti, no kumkum.
///
/// She stands very straight. [seated] drops the legs, for sitting on the
/// floor or on the thinnai.
CutoutRig buildLakshmi({
  required String id,
  required Vector2 feet,
  double facing = 1,
  bool seated = false,
  LakshmiCarrying carrying = LakshmiCarrying.nothing,
}) {
  const headRadius = 13.2;
  final skin = lakshmiSkin;
  final face = Face(
    facing: facing,
    radius: headRadius,
    skin: skin,
    browWeight: 2.2,
  );
  final head = RigPart(
    position: Vector2(0, -101),
    priority: 1,
    draw: (canvas, _) => drawHead(
      canvas,
      radius: headRadius,
      skin: skin,
      hair: _lakshmiHair,
      glasses: true,
    ),
  );
  final blouse = lakshmiBlouse;
  final cuff = Color.lerp(blouse, StoryInk.ink, 0.2)!;
  final phone = carrying == LakshmiCarrying.phone;
  final holding =
      carrying == LakshmiCarrying.coffee || carrying == LakshmiCarrying.rasam;
  final pinch = carrying == LakshmiCarrying.kolamPowder;
  // The near arm, toward whoever she is talking to, does the holding and
  // the pointing.
  final near = Limb(
    position: Vector2(facing * 13.5, -82),
    restAngle: phone
        ? -facing * 2.2
        : holding
        ? -facing * 0.95
        : pinch
        ? -facing * 0.55
        : -facing * 0.1,
    outward: facing < 0 ? 1 : -1,
    bend: phone
        ? -facing * 2.05
        : holding
        ? -facing * 0.75
        : pinch
        ? -facing * 0.35
        : -facing * 0.15,
    upper: 17,
    fore: 16,
    sleeveLength: 12,
    sleeve: blouse,
    cuff: cuff,
    skin: skin,
    priority: 3,
    held: switch (carrying) {
      LakshmiCarrying.phone => drawPhone,
      LakshmiCarrying.coffee => facing > 0 ? _coffeeRight : _coffeeLeft,
      LakshmiCarrying.rasam => facing > 0 ? _rasamRight : _rasamLeft,
      LakshmiCarrying.kolamPowder => _drawPowderPinch,
      LakshmiCarrying.nothing => null,
    },
  );
  final far = Limb(
    position: Vector2(-facing * 13.5, -82),
    restAngle: pinch ? facing * 0.3 : facing * 0.1,
    outward: facing < 0 ? -1 : 1,
    bend: facing * 0.2,
    upper: 17,
    fore: 16,
    sleeveLength: 12,
    sleeve: blouse,
    cuff: cuff,
    skin: skin,
    priority: 2,
    held: pinch ? _drawPowderTin : null,
  );
  final (left, right) = facing < 0 ? (near, far) : (far, near);
  return CutoutRig(
    actorId: id,
    linkColor: StoryInk.leafShade,
    position: feet,
    headRadius: headRadius,
    legs: seated
        ? null
        : RigPart(draw: (canvas, _) => _drawSareeSkirt(canvas, skin)),
    torso: RigPart(
      priority: 1,
      draw: (canvas, _) => _drawSareeTop(canvas, skin, facing),
    ),
    head: head,
    face: face,
    leftArm: left,
    rightArm: right,
    gestureArm: near,
  );
}

final Color lakshmiSkin = Color.lerp(
  StoryInk.skinWarm,
  StoryInk.skinDeep,
  0.45,
)!;

/// The saree's green: deep, cotton, washed a hundred times.
final Color lakshmiSaree = Color.lerp(StoryInk.leafShade, StoryInk.teal, 0.25)!;
final Color lakshmiBlouse = Color.lerp(
  StoryInk.marigoldShade,
  StoryInk.brick,
  0.4,
)!;

/// Grey hair drawn back hard into a knot at the nape, not a strand loose.
void _lakshmiHair(Canvas canvas, double r) {
  final grey = Paint()..color = Color.lerp(StoryInk.paper, StoryInk.ink, 0.42)!;
  final silver = Paint()
    ..color = StoryInk.paper.withValues(alpha: 0.55)
    ..style = PaintingStyle.stroke
    ..strokeWidth = r * 0.06
    ..strokeCap = StrokeCap.round;
  canvas.drawPath(
    Path()
      ..moveTo(-r * 1.02, r * 0.1)
      ..cubicTo(-r * 1.1, -r * 0.92, -r * 0.42, -r * 1.2, 0, -r * 1.16)
      ..cubicTo(r * 0.42, -r * 1.2, r * 1.1, -r * 0.92, r * 1.02, r * 0.1)
      ..lineTo(r * 0.88, -r * 0.24)
      ..quadraticBezierTo(r * 0.52, -r * 0.8, 0, -r * 0.82)
      ..quadraticBezierTo(-r * 0.52, -r * 0.8, -r * 0.88, -r * 0.24)
      ..close(),
    grey,
  );
  // Combed lines, and the knot showing behind the ear.
  for (final dx in [-0.5, 0.0, 0.5]) {
    canvas.drawLine(
      Offset(r * dx * 0.9, -r * 1.1),
      Offset(r * dx * 1.5, -r * 0.6),
      silver,
    );
  }
  canvas.drawCircle(Offset(r * 0.86, -r * 0.42), r * 0.34, grey);
  // The thin line of vibhuti.
  canvas.drawLine(
    Offset(-r * 0.36, -r * 0.5),
    Offset(r * 0.28, -r * 0.5),
    Paint()
      ..color = StoryInk.paper.withValues(alpha: 0.9)
      ..strokeWidth = r * 0.07
      ..strokeCap = StrokeCap.round,
  );
  // The chain her glasses hang from, looping down behind the jaw.
  canvas.drawArc(
    Rect.fromLTRB(-r * 1.0, -r * 0.2, r * 1.0, r * 1.3),
    0.2,
    math.pi - 0.4,
    false,
    Paint()
      ..color = StoryInk.marigold
      ..style = PaintingStyle.stroke
      ..strokeWidth = r * 0.04,
  );
}

void _drawSareeTop(Canvas canvas, Color skin, double facing) {
  canvas.drawRect(const Rect.fromLTRB(-4, -91, 4, -83), Paint()..color = skin);
  // Blouse, then the saree wrapped over it to the hips.
  final blouse = Path()
    ..moveTo(-10, -87)
    ..quadraticBezierTo(-16.5, -86, -16.5, -79)
    ..lineTo(-15, -66)
    ..lineTo(15, -66)
    ..lineTo(16.5, -79)
    ..quadraticBezierTo(16.5, -86, 10, -87)
    ..close();
  canvas.drawPath(blouse, Paint()..color = lakshmiBlouse);
  canvas.drawPath(
    Path()
      ..moveTo(-5, -87)
      ..quadraticBezierTo(0, -80, 5, -87)
      ..close(),
    Paint()..color = skin,
  );
  // A strip of midriff, the saree's waist, and the body of the drape.
  canvas.drawRect(
    const Rect.fromLTRB(-14.5, -66, 14.5, -60),
    Paint()..color = Color.lerp(skin, StoryInk.ink, 0.08)!,
  );
  final drape = Path()
    ..moveTo(-16, -61)
    ..lineTo(16, -61)
    ..quadraticBezierTo(19, -48, 18, -34)
    ..lineTo(-18, -34)
    ..quadraticBezierTo(-19, -48, -16, -61)
    ..close();
  canvas.drawPath(drape, Paint()..color = lakshmiSaree);
  // The pallu: from the near hip, across the chest, over the far shoulder,
  // its marigold border along the edge.
  final pallu = Path()
    ..moveTo(facing * 16, -58)
    ..lineTo(-facing * 6, -88)
    ..quadraticBezierTo(-facing * 13, -90, -facing * 17, -84)
    ..lineTo(-facing * 17.5, -70)
    ..lineTo(facing * 4, -46)
    ..close();
  canvas.drawPath(pallu, Paint()..color = lakshmiSaree);
  canvas.save();
  canvas.clipPath(pallu);
  final fold = Paint()
    ..color = StoryInk.ink.withValues(alpha: 0.12)
    ..strokeWidth = 1.2;
  for (var i = 0; i < 4; i++) {
    canvas.drawLine(
      Offset(facing * (14 - i * 6), -56 + i * 2),
      Offset(-facing * (4 + i * 4), -86 + i * 4),
      fold,
    );
  }
  canvas.restore();
  final border = Paint()
    ..color = StoryInk.marigold
    ..strokeWidth = 1.6
    ..strokeCap = StrokeCap.round;
  canvas.drawLine(Offset(facing * 4, -46), Offset(-facing * 17.5, -70), border);
  canvas.drawLine(Offset(facing * 16, -58), Offset(facing * 4, -46), border);
  // Tucked pleats at the waist.
  final pleat = Paint()
    ..color = StoryInk.ink.withValues(alpha: 0.16)
    ..strokeWidth = 1;
  for (final x in [-7.0, -3.5, 0.0]) {
    canvas.drawLine(Offset(-facing * x, -60), Offset(-facing * x, -36), pleat);
  }
}

/// The saree to the ankle: a fall of pleats down the front, the border at
/// the hem, and plain rubber chappals.
void _drawSareeSkirt(Canvas canvas, Color skin) {
  canvas.drawPath(
    Path()
      ..moveTo(-18, -36)
      ..lineTo(18, -36)
      ..lineTo(17, -3)
      ..lineTo(-17, -3)
      ..close(),
    Paint()..color = lakshmiSaree,
  );
  final pleat = Paint()
    ..color = StoryInk.ink.withValues(alpha: 0.14)
    ..strokeWidth = 1.1;
  for (final x in [-6.0, -2.5, 1.0, 4.5]) {
    canvas.drawLine(Offset(x, -35), Offset(x + 0.8, -5), pleat);
  }
  canvas.drawRect(
    const Rect.fromLTRB(-17, -6.4, 17, -3),
    Paint()..color = StoryInk.marigold,
  );
  canvas.drawRect(
    const Rect.fromLTRB(-17, -7.2, 17, -6.4),
    Paint()..color = StoryInk.brick,
  );
  final sole = Paint()..color = Color.lerp(StoryInk.ink, StoryInk.paper, 0.35)!;
  for (final x in [-11.0, 1.0]) {
    canvas.drawOval(
      Rect.fromLTRB(x + 1, -4, x + 10, -0.6),
      Paint()..color = skin,
    );
    canvas.drawRRect(
      RRect.fromLTRBR(x, -1.4, x + 11, 0.8, const Radius.circular(1.2)),
      sole,
    );
  }
}

/// A steel tumbler in its davara, steam rising: drawn upright whatever the
/// forearm's tilt.
void _coffeeRight(Canvas canvas, Offset hand) =>
    _upright(canvas, hand, 1.7, _coffee);
void _coffeeLeft(Canvas canvas, Offset hand) =>
    _upright(canvas, hand, -1.7, _coffee);
void _rasamRight(Canvas canvas, Offset hand) =>
    _upright(canvas, hand, 1.7, _rasam);
void _rasamLeft(Canvas canvas, Offset hand) =>
    _upright(canvas, hand, -1.7, _rasam);

void _upright(
  Canvas canvas,
  Offset hand,
  double turn,
  void Function(Canvas, Offset) draw,
) {
  canvas.save();
  canvas.translate(hand.dx, hand.dy);
  canvas.rotate(turn);
  canvas.translate(-hand.dx, -hand.dy - 4);
  draw(canvas, hand);
  canvas.restore();
}

final _steel = Color.lerp(StoryInk.paper, StoryInk.ink, 0.22)!;
final _steelLight = Color.lerp(StoryInk.paper, StoryInk.ink, 0.06)!;

void _coffee(Canvas canvas, Offset hand) {
  // The davara, a wide shallow bowl, and the tumbler standing in it.
  canvas.drawPath(
    Path()
      ..moveTo(hand.dx - 8, hand.dy - 2)
      ..lineTo(hand.dx + 8, hand.dy - 2)
      ..lineTo(hand.dx + 6, hand.dy + 3)
      ..lineTo(hand.dx - 6, hand.dy + 3)
      ..close(),
    Paint()..color = _steel,
  );
  canvas.drawPath(
    Path()
      ..moveTo(hand.dx - 4, hand.dy - 13)
      ..lineTo(hand.dx + 4, hand.dy - 13)
      ..lineTo(hand.dx + 3, hand.dy - 2)
      ..lineTo(hand.dx - 3, hand.dy - 2)
      ..close(),
    Paint()..color = _steelLight,
  );
  canvas.drawRect(
    Rect.fromLTRB(hand.dx - 3.6, hand.dy - 13, hand.dx + 3.6, hand.dy - 11.6),
    Paint()
      ..color = Color.lerp(StoryInk.marigoldShade, StoryInk.brickShade, 0.5)!,
  );
  _steam(canvas, Offset(hand.dx, hand.dy - 15));
}

void _rasam(Canvas canvas, Offset hand) {
  canvas.drawPath(
    Path()
      ..moveTo(hand.dx - 9, hand.dy - 6)
      ..quadraticBezierTo(hand.dx, hand.dy + 6, hand.dx + 9, hand.dy - 6)
      ..close(),
    Paint()..color = _steelLight,
  );
  canvas.drawOval(
    Rect.fromLTRB(hand.dx - 9, hand.dy - 8, hand.dx + 9, hand.dy - 4),
    Paint()..color = Color.lerp(StoryInk.brick, StoryInk.marigold, 0.35)!,
  );
  _steam(canvas, Offset(hand.dx, hand.dy - 10));
}

void _steam(Canvas canvas, Offset at) {
  final steam = Paint()
    ..color = StoryInk.paper.withValues(alpha: 0.7)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1
    ..strokeCap = StrokeCap.round;
  for (final dx in [-2.4, 2.4]) {
    canvas.drawPath(
      Path()
        ..moveTo(at.dx + dx, at.dy)
        ..quadraticBezierTo(at.dx + dx + 2.4, at.dy - 3, at.dx + dx, at.dy - 6)
        ..quadraticBezierTo(
          at.dx + dx - 2.4,
          at.dy - 9,
          at.dx + dx,
          at.dy - 11,
        ),
      steam,
    );
  }
}

/// White rice-flour powder trickling from her pinched fingers.
void _drawPowderPinch(Canvas canvas, Offset hand) {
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

/// The tin of kolam powder in the other hand.
void _drawPowderTin(Canvas canvas, Offset hand) {
  canvas.drawRRect(
    RRect.fromLTRBR(
      hand.dx - 5,
      hand.dy - 2,
      hand.dx + 5,
      hand.dy + 8,
      const Radius.circular(1.6),
    ),
    Paint()..color = _steel,
  );
  canvas.drawRect(
    Rect.fromLTRB(hand.dx - 4, hand.dy - 2.6, hand.dx + 4, hand.dy - 0.6),
    Paint()..color = const Color(0xFFFFFFFF),
  );
}
