import 'dart:ui';

import 'package:flame/components.dart';
import 'package:words625/domain/story.dart';
import 'package:words625/views/story/scene/characters/son.dart';
import 'package:words625/views/story/scene/engine/story_palette.dart';
import 'package:words625/views/story/scene/sets/home_dining.dart';
import 'package:words625/views/story/scene/staging/story_staging.dart';

/// Kiran, the landlady's son, drawn in each pose the stories use.
extension SonPoses on StoryStaging {
  List<Component> placeSon(StoryPlacement placement) {
    final x = placement.x * storyWorldWidth;
    switch (placement.pose) {
      case 'floor_meal':
        return [
          register(
            buildSon(
              id: placement.id,
              feet: Vector2(x, 268),
              facing: facing(placement),
              seated: true,
            ),
          ),
          FloorMeal(
            x: x,
            trousers: Color.lerp(StoryInk.ink, StoryInk.paper, 0.32),
            skin: Color.lerp(StoryInk.skinWarm, StoryInk.skinDeep, 0.2)!,
          ),
        ];
      case final pose:
        return [
          register(
            buildSon(
              id: placement.id,
              feet: Vector2(x, ground),
              facing: facing(placement),
              carrying: switch (pose) {
                'standing_suitcase' => SonCarrying.suitcase,
                'standing_phone' => SonCarrying.phone,
                'standing_sweets' => SonCarrying.sweets,
                _ => SonCarrying.nothing,
              },
            ),
          ),
        ];
    }
  }
}
