import 'package:flame/components.dart';
import 'package:words625/domain/story.dart';
import 'package:words625/views/story/scene/characters/raju.dart';
import 'package:words625/views/story/scene/engine/story_palette.dart';
import 'package:words625/views/story/scene/props/auto_rickshaw.dart';
import 'package:words625/views/story/scene/staging/story_staging.dart';

/// Selvam, Riya's auto driver in Chennai, drawn in each pose the stories
/// use: Raju's body and auto, his own face.
extension SelvamPoses on StoryStaging {
  List<Component> placeSelvam(StoryPlacement placement) {
    final x = placement.x * storyWorldWidth;
    const driver = AutoDriver.selvam;
    switch (placement.pose) {
      case 'in_auto':
        final dx = x - 260;
        return [
          AutoRickshawBack(dx: dx),
          register(
            buildRaju(id: placement.id, seat: Vector2(x, 200), driver: driver),
          ),
          AutoRickshawFront(dx: dx),
          AutoCharm(dx: dx),
        ];
      case 'in_auto_turned':
        // Turned round to talk to the passenger behind him.
        final dx = x - 260;
        return [
          AutoRickshawBack(dx: dx),
          register(
            buildRaju(
              id: placement.id,
              seat: Vector2(x, 200),
              facing: 1,
              driver: driver,
            ),
          ),
        ];
      case 'standing':
        return [
          register(
            buildRaju(
              id: placement.id,
              seat: Vector2(x, ground - 46),
              standing: true,
              driver: driver,
            ),
          ),
        ];
      default:
        return unplaced(placement);
    }
  }
}
