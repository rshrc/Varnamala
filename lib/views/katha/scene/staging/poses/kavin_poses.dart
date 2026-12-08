import 'package:flame/components.dart';
import 'package:words625/domain/katha.dart';
import 'package:words625/views/katha/scene/characters/kavin.dart';
import 'package:words625/views/katha/scene/engine/katha_palette.dart';
import 'package:words625/views/katha/scene/props/kite.dart';
import 'package:words625/views/katha/scene/staging/katha_staging.dart';

/// Kavin, drawn in each pose the stories use.
extension KavinPoses on KathaStaging {
  List<Component> placeKavin(KathaPlacement placement) {
    final x = placement.x * kathaWorldWidth;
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
