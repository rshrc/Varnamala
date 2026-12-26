import 'dart:math' as math;

import 'package:flame/components.dart';
import 'package:words625/domain/story.dart';
import 'package:words625/views/story/scene/characters/riya.dart';
import 'package:words625/views/story/scene/engine/story_palette.dart';
import 'package:words625/views/story/scene/props/auto_rickshaw.dart';
import 'package:words625/views/story/scene/engine/face.dart';
import 'package:words625/views/story/scene/sets/cinema.dart';
import 'package:words625/views/story/scene/sets/home_dining.dart';
import 'package:words625/views/story/scene/sets/pg_room.dart';
import 'package:words625/views/story/scene/staging/story_staging.dart';

/// Riya, drawn in each pose the stories use.
extension RiyaPoses on StoryStaging {
  List<Component> placeRiya(StoryPlacement placement) {
    final x = placement.x * storyWorldWidth;
    switch (placement.pose) {
      case 'in_auto_back':
        // In the back seat of the auto the driver's pose has drawn: only her
        // upper body shows over the side, and the auto's front goes on after
        // her so it hides the rest.
        final driver = panel.characters
            .where((c) => c.rig == 'char.selvam' || c.rig == 'char.raju')
            .firstOrNull;
        final dx = driver == null ? 0.0 : driver.x * storyWorldWidth - 260;
        return [
          register(
            buildRiya(
              id: placement.id,
              feet: Vector2(x, 262),
              facing: -1,
              seated: true,
              carrying: RiyaCarrying.nothing,
            ),
          ),
          AutoRickshawFront(dx: dx),
          AutoCharm(dx: dx),
        ];
      case 'in_bed' || 'asleep':
        // Ill in bed, under the quilt, head on the pillow; lying on her
        // side with the head turned back up so the face still reads.
        final left = x - 40;
        final rig = buildRiya(
          id: placement.id,
          feet: Vector2(left + 144, 179 + BedBack.drop),
          carrying: RiyaCarrying.nothing,
        )..angle = -math.pi / 2;
        rig.head.angle = math.pi / 2 - 0.55;
        rig.rightArm.angle = 0.25;
        if (placement.pose == 'asleep') rig.face.settle(FaceExpression.asleep);
        return [BedBack(left: left), register(rig), Blanket(left: left)];
      case 'floor_meal':
        // Cross-legged on the floor, a plate in front of her.
        return [
          register(
            buildRiya(
              id: placement.id,
              feet: Vector2(x, 266),
              facing: facing(placement),
              seated: true,
              carrying: RiyaCarrying.nothing,
            ),
          ),
          FloorMeal(x: x, skin: riyaSkin),
        ];
      case 'in_cinema':
        // In the front row; the seat backs hide her below the shoulders.
        return [
          register(
            buildRiya(
              id: placement.id,
              feet: Vector2(x, CinemaBackdrop.seatedFeet),
              facing: facing(placement),
              seated: true,
              carrying: RiyaCarrying.nothing,
            ),
          ),
        ];
      case final pose when pose.startsWith('on_bed'):
        // Sitting on the edge of the bed: the mattress hides her legs.
        final left = x - 70;
        return [
          BedBack(left: left),
          register(
            buildRiya(
              id: placement.id,
              feet: Vector2(x, BedBack.mattressTop + BedBack.drop + 50),
              facing: facing(placement),
              seated: true,
              carrying: pose == 'on_bed_phone'
                  ? RiyaCarrying.phone
                  : RiyaCarrying.nothing,
            ),
          ),
          BedFront(left: left, legsAt: x),
        ];
      case final pose:
        return [
          register(
            buildRiya(
              id: placement.id,
              feet: Vector2(x, ground),
              facing: facing(placement),
              carrying: switch (pose) {
                'standing_phone' => RiyaCarrying.phone,
                'standing_tea' => RiyaCarrying.tea,
                'kolam' => RiyaCarrying.kolamPowder,
                'standing' => RiyaCarrying.nothing,
                _ => RiyaCarrying.trolley,
              },
            ),
          ),
        ];
    }
  }
}
