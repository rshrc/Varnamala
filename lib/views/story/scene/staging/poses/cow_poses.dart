import 'package:flame/components.dart';
import 'package:words625/domain/story.dart';
import 'package:words625/views/story/scene/engine/story_palette.dart';
import 'package:words625/views/story/scene/sets/signal.dart';
import 'package:words625/views/story/scene/staging/story_staging.dart';

/// The cow, drawn in each pose the stories use.
extension CowPoses on StoryStaging {
  List<Component> placeCow(StoryPlacement placement) {
    final x = placement.x * storyWorldWidth;
    switch (placement.pose) {
      case _:
        return [
          register(RoadCow(actorId: placement.id, position: Vector2(x, 246))),
        ];
    }
  }
}
