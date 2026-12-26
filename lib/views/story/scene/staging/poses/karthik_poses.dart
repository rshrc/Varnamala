import 'package:flame/components.dart';
import 'package:words625/domain/story.dart';
import 'package:words625/views/story/scene/characters/karthik.dart';
import 'package:words625/views/story/scene/engine/story_palette.dart';
import 'package:words625/views/story/scene/sets/cinema.dart';
import 'package:words625/views/story/scene/staging/story_staging.dart';

/// Karthik, drawn in each pose the stories use.
extension KarthikPoses on StoryStaging {
  List<Component> placeKarthik(StoryPlacement placement) {
    final x = placement.x * storyWorldWidth;
    final inCinema = placement.pose == 'in_cinema';
    return [
      register(
        buildKarthik(
          id: placement.id,
          feet: Vector2(x, inCinema ? CinemaBackdrop.seatedFeet : ground),
          facing: facing(placement),
          seated: inCinema,
          carrying: switch (placement.pose) {
            'standing_tea' => KarthikCarrying.tea,
            'standing_phone' => KarthikCarrying.phone,
            _ => KarthikCarrying.nothing,
          },
        ),
      ),
    ];
  }
}
