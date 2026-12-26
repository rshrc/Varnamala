import 'package:flame/components.dart';
import 'package:words625/domain/story.dart';
import 'package:words625/views/story/scene/characters/kavin.dart';
import 'package:words625/views/story/scene/engine/story_palette.dart';
import 'package:words625/views/story/scene/props/kite.dart';
import 'package:words625/views/story/scene/staging/story_staging.dart';

/// Kavin, drawn in each pose the stories use.
extension KavinPoses on StoryStaging {
  List<Component> placeKavin(StoryPlacement placement) {
    final x = placement.x * storyWorldWidth;
    final facing = this.facing(placement);
    switch (placement.pose) {
      case 'flying_kite':
        // The kite flies high on the side he faces, its line in his raised
        // hand.
        final rig = buildKavin(
          id: placement.id,
          feet: Vector2(x, ground),
          facing: facing,
          kite: true,
        );
        final arm = facing >= 0 ? rig.rightArm : rig.leftArm;
        return [
          register(rig),
          KiteInSky(hand: arm, at: Vector2(x + facing * 64, 46)),
        ];
      default:
        return [
          register(
            buildKavin(
              id: placement.id,
              feet: Vector2(x, ground),
              facing: facing,
              comics: placement.pose == 'standing_comics',
            ),
          ),
        ];
    }
  }
}
