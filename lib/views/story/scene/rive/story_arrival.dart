import 'dart:ui';

import 'package:rive/rive.dart' show File, Vec2D, HitResult;
import 'package:words625/domain/story.dart';
import 'package:words625/views/story/scene/engine/story_palette.dart';
import 'package:words625/views/story/scene/rive/story_expression.dart';
import 'package:words625/views/story/scene/rive/story_rive_actor.dart';
import 'package:words625/views/story/scene/rive/story_rive_controls.dart';
import 'package:words625/views/story/scene/rive/story_rive_driver.dart';
import 'package:words625/views/story/scene/rive/story_rive_stage.dart';

/// One composite per panel. The invisible actors give the reader its normal
/// cue targets, lip tracks, word glows and picture bubble anchors.
class StoryArrival {
  StoryArrival._(this.stage, this.panel);

  final StoryRiveStage stage;
  final String panel;

  static StoryArrival? open(File file, StoryPanel panel) {
    final key = panel.background.replaceFirst('bg.', '');
    if (!const {
      'bus_stand',
      'street_auto',
      'signal',
      'pg_door',
    }.contains(key)) {
      return null;
    }
    final stage = StoryRiveStage.open(
      file,
      'Arrival',
      at: Offset.zero,
      origin: Offset.zero,
      zoom: storyWorldWidth / 1000,
      look: {'panel': key},
    );
    return stage == null ? null : StoryArrival._(stage, key);
  }

  Iterable<StoryRiveActor> get actors sync* {
    final seated = panel == 'signal';
    final x = switch (panel) {
      'bus_stand' => 180.0,
      'street_auto' => 120.0,
      'signal' => 318.0,
      _ => 132.0,
    };
    yield StoryRiveActor(
      actorId: 'dev',
      stage: stage,
      controls: const StoryRiveControls.dev(),
      headHeight: seated ? 86 : 144,
      position: Offset(x, seated ? 188 : 230),
    );
    if (panel == 'street_auto' || seated) {
      yield StoryRiveDriver(
        actorId: 'raju',
        stage: stage,
        headHeight: 86,
        turned: seated,
        controls: StoryRiveControls.driver(
          action: seated ? 'turnedAction' : 'rajuAction',
        ),
        position: Offset(seated ? 244 : 238, 188),
      );
    }
    if (panel == 'pg_door') {
      yield StoryRiveActor(
        actorId: 'landlady',
        stage: stage,
        controls: const StoryRiveControls.landlady(),
        restAction: 'arms_folded',
        headHeight: 144,
        position: Offset(272, 230),
      );
    }
  }

  /// Both sides of each exchange, even when the other person is silent.
  /// Use the script's beat IDs so skipping or replaying needs no history.
  void direct(StoryBeat beat, Iterable<StoryRiveActor> cast) {
    final (dev, other) = _faces(beat.id);
    for (final actor in cast) {
      actor.holdExpression(actor.actorId == 'dev' ? dev : other);
    }
  }

  (StoryExpression, StoryExpression) _faces(String id) => switch (id) {
    // The quote surprises Dev. By the counteroffer he's standing firm.
    'b04' || 'b05' => (StoryExpression.smile, StoryExpression.smile),
    'b06' => (StoryExpression.wary, StoryExpression.listening),
    'b07' => (StoryExpression.startled, StoryExpression.pleased),
    'b08' => (StoryExpression.firm, StoryExpression.skeptical),
    'b09' => (StoryExpression.firm, StoryExpression.pleased),
    'b10' => (StoryExpression.firm, StoryExpression.skeptical),
    'b11' => (StoryExpression.firm, StoryExpression.amused),
    'b12' => (StoryExpression.wary, StoryExpression.firm),
    'b13' => (StoryExpression.wary, StoryExpression.listening),
    'b14' => (StoryExpression.listening, StoryExpression.smile),
    // Small talk gives way to frustration with the traffic.
    'b15' || 'b16' => (StoryExpression.smile, StoryExpression.listening),
    'b17' || 'b18' => (StoryExpression.wary, StoryExpression.listening),
    'b19' => (StoryExpression.smile, StoryExpression.amused),
    'b20' || 'b21' => (StoryExpression.listening, StoryExpression.firm),
    'b22' => (StoryExpression.listening, StoryExpression.wary),
    // The landlady sizes him up, then lets him think it's settled.
    'b23' || 'b24' => (StoryExpression.wary, StoryExpression.skeptical),
    'b25' => (StoryExpression.listening, StoryExpression.skeptical),
    'b26' ||
    'b27' ||
    'b28' => (StoryExpression.wary, StoryExpression.skeptical),
    'b29' || 'b30' => (StoryExpression.startled, StoryExpression.firm),
    'b31' || 'b32' => (StoryExpression.wary, StoryExpression.skeptical),
    'b33' => (StoryExpression.listening, StoryExpression.pleased),
    'b34' => (StoryExpression.listening, StoryExpression.listening),
    'b35' => (StoryExpression.smile, StoryExpression.listening),
    'b36' => (StoryExpression.smile, StoryExpression.amused),
    'b37' => (StoryExpression.listening, StoryExpression.pleased),
    _ => (StoryExpression.listening, StoryExpression.listening),
  };

  bool tap(Offset world) {
    final machine = stage.stateMachine;
    final local = world / stage.zoom;
    final point = Vec2D.fromValues(local.dx, local.dy);
    final down = machine.pointerDown(point);
    final up = machine.pointerUp(point);
    return down != HitResult.none || up != HitResult.none;
  }
}
