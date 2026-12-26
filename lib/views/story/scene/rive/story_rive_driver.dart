import 'package:words625/views/story/scene/rive/story_rive_actor.dart';
import 'package:words625/views/story/scene/rive/story_rive_controls.dart';

/// Whoever drives the auto. He may be [turned] round to talk to his passenger,
/// and then looks back at the road to wave something off it, or to drive.
class StoryRiveDriver extends StoryRiveActor {
  StoryRiveDriver({
    required super.actorId,
    required super.stage,
    required super.headHeight,
    required this.turned,
    super.controls = const StoryRiveControls.driver(),
    required super.position,
  });

  final bool turned;
  bool _lookingBack = true;

  @override
  String get restAction => turned && _lookingBack ? 'idle' : 'drive';

  /// Turns to the passenger, or keeps his eyes on the road.
  void lookBack(bool back) {
    if (back == _lookingBack) return;
    _lookingBack = back;
    endAction();
  }

  @override
  void startAction(String action) {
    _faceRoad(action == 'wave');
    super.startAction(action);
  }

  @override
  void endAction() {
    super.endAction();
    _faceRoad(!_lookingBack);
  }

  void _faceRoad(bool facing) {
    if (turned) stage.set('driverFacing', facing ? 'right' : 'left');
  }
}
