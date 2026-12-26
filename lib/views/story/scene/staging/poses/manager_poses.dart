import 'package:flame/components.dart';
import 'package:words625/domain/story.dart';
import 'package:words625/views/story/scene/characters/manager.dart';
import 'package:words625/views/story/scene/engine/story_palette.dart';
import 'package:words625/views/story/scene/staging/story_staging.dart';

/// The PG manager, drawn in each pose the stories use.
extension ManagerPoses on StoryStaging {
  List<Component> placeManager(StoryPlacement placement) => [
    register(
      buildManager(
        id: placement.id,
        feet: Vector2(placement.x * storyWorldWidth, ground),
        facing: facing(placement),
      ),
    ),
  ];
}

/// The broker of episode 2: the manager's body, his own look.
extension BrokerPoses on StoryStaging {
  List<Component> placeBroker(StoryPlacement placement) => [
    register(
      buildManager(
        id: placement.id,
        feet: Vector2(placement.x * storyWorldWidth, ground),
        facing: facing(placement),
        broker: true,
      ),
    ),
  ];
}
