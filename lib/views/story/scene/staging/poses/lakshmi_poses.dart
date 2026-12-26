import 'package:flame/components.dart';
import 'package:words625/domain/story.dart';
import 'package:words625/views/story/scene/characters/lakshmi.dart';
import 'package:words625/views/story/scene/engine/story_palette.dart';
import 'package:words625/views/story/scene/sets/home_dining.dart';
import 'package:words625/views/story/scene/staging/story_staging.dart';

/// Lakshmi aunty, drawn in each pose the stories use.
extension LakshmiPoses on StoryStaging {
  List<Component> placeLakshmi(StoryPlacement placement) {
    final x = placement.x * storyWorldWidth;
    final facing = this.facing(placement);
    if (placement.pose == 'floor_meal') {
      // Cross-legged on the floor, her saree over her knees, a plate.
      return [
        register(
          buildLakshmi(
            id: placement.id,
            feet: Vector2(x, 266),
            facing: facing,
            seated: true,
          ),
        ),
        FloorMeal(x: x, trousers: lakshmiSaree, skin: lakshmiSkin),
      ];
    }
    return [
      register(
        buildLakshmi(
          id: placement.id,
          feet: Vector2(x, ground),
          facing: facing,
          carrying: switch (placement.pose) {
            'standing_coffee' => LakshmiCarrying.coffee,
            'standing_rasam' => LakshmiCarrying.rasam,
            'kolam' => LakshmiCarrying.kolamPowder,
            'standing_phone' => LakshmiCarrying.phone,
            _ => LakshmiCarrying.nothing,
          },
        ),
      ),
    ];
  }
}
