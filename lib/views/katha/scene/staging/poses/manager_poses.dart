import 'package:flame/components.dart';
import 'package:words625/domain/katha.dart';
import 'package:words625/views/katha/scene/characters/manager.dart';
import 'package:words625/views/katha/scene/engine/katha_palette.dart';
import 'package:words625/views/katha/scene/staging/katha_staging.dart';

/// The PG manager, drawn in each pose the stories use.
extension ManagerPoses on KathaStaging {
  List<Component> placeManager(KathaPlacement placement) => [
    register(
      buildManager(
        id: placement.id,
        feet: Vector2(placement.x * kathaWorldWidth, ground),
        facing: facing(placement),
      ),
    ),
  ];
}

/// The broker of episode 2: the manager's body, his own look.
extension BrokerPoses on KathaStaging {
  List<Component> placeBroker(KathaPlacement placement) => [
    register(
      buildManager(
        id: placement.id,
        feet: Vector2(placement.x * kathaWorldWidth, ground),
        facing: facing(placement),
        broker: true,
      ),
    ),
  ];
}
