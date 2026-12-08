import 'package:flame/components.dart';
import 'package:words625/domain/katha.dart';
import 'package:words625/views/katha/scene/characters/lakshmi.dart';
import 'package:words625/views/katha/scene/engine/katha_palette.dart';
import 'package:words625/views/katha/scene/sets/home_dining.dart';
import 'package:words625/views/katha/scene/staging/katha_staging.dart';

/// Lakshmi aunty, drawn in each pose the stories use.
extension LakshmiPoses on KathaStaging {
  List<Component> placeLakshmi(KathaPlacement placement) {
    final x = placement.x * kathaWorldWidth;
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
