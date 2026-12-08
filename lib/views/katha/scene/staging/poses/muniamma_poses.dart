import 'package:flame/components.dart';
import 'package:words625/domain/katha.dart';
import 'package:words625/views/katha/scene/characters/muniamma.dart';
import 'package:words625/views/katha/scene/engine/katha_palette.dart';
import 'package:words625/views/katha/scene/staging/katha_staging.dart';

/// Muniamma, drawn in each pose the stories use: always on her mat, behind
/// her heaps (which the veg_corner set draws in front of her).
extension MuniammaPoses on KathaStaging {
  List<Component> placeMuniamma(KathaPlacement placement) => [
    register(
      buildMuniamma(
        id: placement.id,
        seat: Vector2(placement.x * kathaWorldWidth, 204),
        facing: facing(placement),
      ),
    ),
  ];
}
