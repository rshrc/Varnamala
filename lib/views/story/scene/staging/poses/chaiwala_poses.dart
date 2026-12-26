import 'package:flame/components.dart';
import 'package:words625/domain/story.dart';
import 'package:words625/views/story/scene/characters/chaiwala.dart';
import 'package:words625/views/story/scene/engine/story_palette.dart';
import 'package:words625/views/story/scene/sets/chai_stall.dart';
import 'package:words625/views/story/scene/staging/story_staging.dart';

/// The chaiwala, drawn in each pose the stories use.
extension ChaiwalaPoses on StoryStaging {
  List<Component> placeChaiwala(StoryPlacement placement) {
    final x = placement.x * storyWorldWidth;
    switch (placement.pose) {
      case _:
        // Behind his counter: the counter is drawn after him and hides his legs.
        return [
          register(buildChaiwala(id: placement.id, waist: Vector2(x, 178))),
          ChaiCounterFront(),
        ];
    }
  }
}
