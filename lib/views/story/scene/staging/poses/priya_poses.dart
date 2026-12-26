import 'package:flame/components.dart';
import 'package:words625/domain/story.dart';
import 'package:words625/views/story/scene/characters/priya.dart';
import 'package:words625/views/story/scene/engine/story_palette.dart';
import 'package:words625/views/story/scene/staging/story_staging.dart';

/// Priya, drawn in each pose the stories use.
extension PriyaPoses on StoryStaging {
  List<Component> placePriya(StoryPlacement placement) {
    final x = placement.x * storyWorldWidth;
    switch (placement.pose) {
      case _:
        return [
          register(
            buildPriya(
              id: placement.id,
              feet: Vector2(x, ground),
              facing: facing(placement),
            ),
          ),
        ];
    }
  }
}
