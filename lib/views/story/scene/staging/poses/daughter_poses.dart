import 'package:flame/components.dart';
import 'package:words625/domain/story.dart';
import 'package:words625/views/story/scene/characters/daughter.dart';
import 'package:words625/views/story/scene/engine/story_palette.dart';
import 'package:words625/views/story/scene/staging/story_staging.dart';

extension DaughterPoses on StoryStaging {
  List<Component> placeDaughter(StoryPlacement placement) {
    final x = placement.x * storyWorldWidth;
    return [
      register(
        buildDaughter(
          id: placement.id,
          feet: Vector2(x, ground),
          facing: facing(placement),
        ),
      ),
    ];
  }
}
