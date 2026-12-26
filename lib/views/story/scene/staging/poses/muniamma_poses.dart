import 'package:flame/components.dart';
import 'package:words625/domain/story.dart';
import 'package:words625/views/story/scene/characters/muniamma.dart';
import 'package:words625/views/story/scene/engine/story_palette.dart';
import 'package:words625/views/story/scene/staging/story_staging.dart';

/// Muniamma, drawn in each pose the stories use: always on her mat, behind
/// her heaps (which the veg_corner set draws in front of her).
extension MuniammaPoses on StoryStaging {
  List<Component> placeMuniamma(StoryPlacement placement) => [
    register(
      buildMuniamma(
        id: placement.id,
        seat: Vector2(placement.x * storyWorldWidth, 204),
        facing: facing(placement),
      ),
    ),
  ];
}
