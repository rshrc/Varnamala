import 'package:flutter/painting.dart';
import 'package:words625/core/logger.dart';
import 'package:words625/views/story/scene/engine/story_mouth.dart';
import 'package:words625/views/story/scene/engine/story_speaker.dart';
import 'package:words625/views/story/scene/rive/story_expression.dart';
import 'package:words625/views/story/scene/rive/story_rive_controls.dart';
import 'package:words625/views/story/scene/rive/story_rive_moves.dart';
import 'package:words625/views/story/scene/rive/story_rive_stage.dart';

/// A character the Rive cast draws, acted on by cues like any other.
///
/// The drawing belongs to [stage]; this holds where they are, what they are
/// doing and for how long. In the auto two actors share one stage, each with
/// its own [controls].
class StoryRiveActor implements StorySpeaker {
  StoryRiveActor({
    required this.actorId,
    required this.stage,
    required this.controls,
    required this.headHeight,
    this.restAction = 'idle',
    required this.position,
  });

  final StoryRiveStage stage;
  final StoryRiveControls controls;

  /// How far the top of the head is above [position].
  final double headHeight;

  /// What they do between moves.
  final String restAction;

  StoryExpression _expression = StoryExpression.smile;

  /// A new line replaces the previous reaction, including on replay or seek.
  void holdExpression(StoryExpression expression) {
    _expression = expression;
    _emotionLeft = 0;
    stage.set(controls.emotion, expression.emotion);
    if (_talkLeft <= 0) stage.set(controls.mouth, expression.mouth);
  }

  String get _restMouth => _emotionLeft > 0 ? 'auto' : _expression.mouth;

  String? _action;
  double _actionLeft = 0;
  double _emotionLeft = 0;
  double _talkLeft = 0;

  final String actorId;
  final Offset position;
  bool reducedMotion = false;
  @override
  void talk(double seconds) {
    _talkLeft = seconds;
    stage
      ..set(controls.mouth, 'auto')
      ..set(controls.talking, true);
  }

  @override
  void shapeMouth(StoryMouth mouth) => stage.set(controls.mouth, mouth.name);

  @override
  void hush() {
    _talkLeft = 0;
    stage
      ..set(controls.talking, false)
      ..set(controls.mouth, _restMouth);
  }

  double perform(String anim, double seconds) {
    // The price lands on the bag-drop cue, at the end of the line.
    if (anim == 'bag_drop') holdExpression(StoryExpression.stunned);
    final move = storyRiveMoves[anim];
    if (move == null) {
      logger.w('Story: the Rive cast has no move called "$anim" yet');
      return 0;
    }
    final StoryRiveMove(:action, :emotion, :bag) = move;
    if (bag != null && controls.bag != null) stage.set(controls.bag!, bag);
    if (emotion != null) {
      stage.set(controls.emotion, emotion);
      _emotionLeft = move.seconds;
      if (_talkLeft <= 0) stage.set(controls.mouth, _restMouth);
    }
    if (action != null && !reducedMotion) {
      startAction(action);
      _actionLeft = move.seconds;
    }
    return move.seconds + 0.3;
  }

  /// Begins a move of the body.
  void startAction(String action) {
    if (_action == action) {
      // The same move again: back to rest first, or nothing changes.
      stage
        ..set(controls.action, restAction)
        ..settle();
    }
    stage.set(controls.action, action);
    _action = action;
  }

  /// Goes back to rest after a move.
  void endAction() {
    _action = null;
    stage.set(controls.action, restAction);
  }

  void update(double dt) {
    if (_actionLeft > 0 && (_actionLeft -= dt) <= 0) endAction();
    if (_emotionLeft > 0 && (_emotionLeft -= dt) <= 0) {
      holdExpression(_expression);
    }
    if (_talkLeft > 0 && (_talkLeft -= dt) <= 0) hush();
  }
}
