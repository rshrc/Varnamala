import 'dart:ui';

import 'package:flame/components.dart';
import 'package:words625/views/story/scene/engine/story_palette.dart';
import 'package:words625/views/story/scene/engine/paint_kit.dart';

/// `bg.meeting_room`: a glass box with a view, a screen on the wall, and a
/// long table across the front. The table is drawn by [MeetingTable] so it
/// can stand in front of the people.
class MeetingRoomBackdrop extends PositionComponent {
  MeetingRoomBackdrop() : super(priority: -10);

  late final Picture _picture = recordPicture(_paint);

  @override
  void render(Canvas canvas) => canvas.drawPicture(_picture);

  static void _paint(Canvas canvas) {
    canvas.drawRect(
      const Rect.fromLTWH(0, 0, storyWorldWidth, storyWorldHeight),
      fillOf(Color.lerp(StoryInk.paper, StoryInk.teal, 0.1)!),
    );
    // A window wall, left, with the city in it.
    const glass = Rect.fromLTRB(0, 0, 96, 226);
    canvas.drawRect(
      glass,
      fillOf(Color.lerp(StoryInk.paper, StoryInk.teal, 0.3)!),
    );
    final tower = fillOf(Color.lerp(StoryInk.paper, StoryInk.teal, 0.5)!);
    for (final (l, t, w) in [
      (0.0, 90.0, 24.0),
      (28.0, 60.0, 30.0),
      (64.0, 100.0, 28.0),
    ]) {
      canvas.drawRect(Rect.fromLTRB(l, t, l + w, 226), tower);
    }
    for (final x in [32.0, 64.0]) {
      canvas.drawRect(
        Rect.fromLTWH(x - 1, 0, 2, 226),
        fillOf(StoryInk.shutter),
      );
    }
    canvas.drawRect(
      const Rect.fromLTRB(96, 0, 102, 226),
      fillOf(StoryInk.shutter),
    );
    // A frosted band across the glass, at eye height.
    canvas.drawRect(
      const Rect.fromLTRB(0, 120, 96, 132),
      fillOf(StoryInk.paper.withValues(alpha: 0.55)),
    );
    // Carpet.
    canvas.drawRect(
      const Rect.fromLTRB(0, 226, storyWorldWidth, storyWorldHeight),
      fillOf(Color.lerp(StoryInk.ink, StoryInk.teal, 0.35)!),
    );
    canvas.drawRRect(
      RRect.fromLTRBR(124, 16, 284, 114, const Radius.circular(4)),
      fillOf(StoryInk.ink),
    );
    canvas.drawRect(
      const Rect.fromLTRB(200, 114, 208, 122),
      fillOf(StoryInk.ink),
    );
    // A plant in the corner that someone waters, and a whiteboard doodle.
    canvas.drawRect(
      const Rect.fromLTRB(354, 190, 380, 226),
      fillOf(StoryInk.brick),
    );
    for (var i = 0; i < 7; i++) {
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(356 + i * 4.0, 176 - (i % 3) * 10.0),
          width: 10,
          height: 22,
        ),
        fillOf(i.isEven ? StoryInk.leaf : StoryInk.leafShade),
      );
    }
    canvas.drawRect(
      const Rect.fromLTRB(300, 30, 392, 96),
      fillOf(StoryInk.paper),
    );
    canvas.drawRect(
      const Rect.fromLTRB(300, 30, 392, 96),
      strokeOf(StoryInk.shutter, 2),
    );
    final marker = strokeOf(StoryInk.teal, 1.6);
    canvas.drawPath(
      Path()
        ..moveTo(310, 86)
        ..lineTo(330, 72)
        ..lineTo(348, 78)
        ..lineTo(380, 44),
      marker,
    );
    canvas.drawLine(const Offset(372, 44), const Offset(380, 44), marker);
    canvas.drawLine(const Offset(380, 44), const Offset(380, 52), marker);
    // Two circles and an arrow: a plan nobody remembers.
    canvas.drawCircle(const Offset(318, 48), 7, strokeOf(StoryInk.brick, 1.4));
    canvas.drawCircle(const Offset(346, 52), 6, strokeOf(StoryInk.brick, 1.4));
  }
}

/// The meeting table, in front of everyone: a long top, its edge, and a laptop
/// at each place.
class MeetingTable extends PositionComponent {
  MeetingTable({required this.laptops}) : super(priority: 6);

  final List<double> laptops;

  @override
  void render(Canvas canvas) {
    final wood = Color.lerp(StoryInk.marigoldShade, StoryInk.ink, 0.25)!;
    canvas.drawRect(
      const Rect.fromLTRB(0, 196, storyWorldWidth, 204),
      fillOf(Color.lerp(wood, StoryInk.paper, 0.2)!),
    );
    canvas.drawRect(
      const Rect.fromLTRB(0, 204, storyWorldWidth, storyWorldHeight),
      fillOf(wood),
    );
    canvas.drawRect(
      const Rect.fromLTRB(0, 204, storyWorldWidth, 208),
      fillOf(StoryInk.ink.withValues(alpha: 0.25)),
    );
    for (final x in laptops) {
      // Lid, seen from behind, with a sticker.
      canvas.drawPath(
        Path()
          ..moveTo(x - 20, 198)
          ..lineTo(x - 17, 176)
          ..lineTo(x + 17, 176)
          ..lineTo(x + 20, 198)
          ..close(),
        fillOf(Color.lerp(StoryInk.paper, StoryInk.ink, 0.35)!),
      );
      canvas.drawCircle(Offset(x + 6, 186), 3, fillOf(StoryInk.marigold));
      canvas.drawRect(
        Rect.fromLTRB(x - 22, 197, x + 22, 200),
        fillOf(Color.lerp(StoryInk.paper, StoryInk.ink, 0.45)!),
      );
    }
    // A tea glass someone forgot.
    canvas.drawRect(
      const Rect.fromLTRB(150, 186, 158, 198),
      fillOf(
        Color.lerp(
          StoryInk.marigold,
          StoryInk.brick,
          0.4,
        )!.withValues(alpha: 0.8),
      ),
    );
  }
}
