import 'package:flame/components.dart';
import 'package:words625/domain/story.dart';
import 'package:words625/views/story/scene/characters/amma.dart';
import 'package:words625/views/story/scene/engine/story_palette.dart';
import 'package:words625/views/story/scene/staging/story_staging.dart';

extension AmmaPoses on StoryStaging {
  List<Component> placeAmma(StoryPlacement placement) {
    final x = placement.x * storyWorldWidth;
    return [
      register(
        buildAmma(
          id: placement.id,
          feet: Vector2(x, ground),
          facing: facing(placement),
          carrying: placement.pose == 'standing_phone'
              ? AmmaCarrying.phone
              : AmmaCarrying.nothing,
        ),
      ),
    ];
  }
}
