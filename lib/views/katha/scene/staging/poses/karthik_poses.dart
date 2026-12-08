import 'package:flame/components.dart';
import 'package:words625/domain/katha.dart';
import 'package:words625/views/katha/scene/characters/karthik.dart';
import 'package:words625/views/katha/scene/engine/katha_palette.dart';
import 'package:words625/views/katha/scene/sets/cinema.dart';
import 'package:words625/views/katha/scene/staging/katha_staging.dart';

/// Karthik, drawn in each pose the stories use.
extension KarthikPoses on KathaStaging {
  List<Component> placeKarthik(KathaPlacement placement) {
    final x = placement.x * kathaWorldWidth;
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
