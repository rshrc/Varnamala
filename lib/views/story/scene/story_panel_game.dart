import 'story_stage.dart';

import 'dart:async' as async;
import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flame/game.dart';
import 'package:words625/core/logger.dart';
import 'package:words625/domain/story.dart';
import 'package:words625/views/story/scene/bubbles/picture_bubble.dart';
import 'package:words625/views/story/scene/engine/story_actor.dart';
import 'package:words625/views/story/scene/engine/story_mouth.dart';
import 'package:words625/views/story/scene/engine/story_palette.dart';
import 'package:words625/views/story/scene/engine/story_speaker.dart';
import 'package:words625/views/story/scene/engine/paper_grain.dart';
import 'package:words625/views/story/scene/staging/story_backdrops.dart';
import 'package:words625/views/story/scene/staging/story_props.dart';
import 'package:words625/views/story/scene/staging/story_staging.dart';

/// One story panel, played in Flame.
///
/// **It sleeps when nothing moves.** A Flame game normally ticks at 60fps for
/// as long as it is on screen, and on the web every tick redraws the whole
/// screen - the same cost that made the course path janky on iPhones. So the
/// engine runs only while a move, a glow or a blink is actually in progress
/// ([wake]), and pauses itself the moment the scene is still.
class StoryPanelGame extends FlameGame implements StoryStage {
  StoryPanelGame({
    required this.scene,
    required this.panel,
    this.reducedMotion = false,
  }) : super(
         camera: CameraComponent.withFixedResolution(
           width: storyWorldWidth,
           height: storyWorldHeight,
         ),
       );

  final StoryScene scene;
  final StoryPanel panel;

  /// Moves become instant poses and idle life stops.
  bool reducedMotion;

  final Map<String, StoryActor> _actors = {};
  PictureBubble? _bubble;
  @override
  bool tapScene(Offset point) => false;

  double _clock = 0;
  double _awakeUntil = 0;

  @override
  Color backgroundColor() => StoryInk.paper;

  @override
  Future<void> onLoad() async {
    camera.viewfinder.anchor = Anchor.topLeft;
    for (final piece in storyBackground(panel.background)) {
      world.add(piece);
      // A backdrop with a life of its own (the crane, the Deepavali lights)
      // answers to cues like any prop.
      if (piece is StoryActor) _register(piece);
    }
    for (final placement in panel.characters) {
      world.addAll(_staging.place(placement));
    }
    for (final prop in panel.props) {
      final piece = _staging.setPieceFor(prop);
      if (piece != null) {
        world.add(piece);
        continue;
      }
      final actor = _staging.actorFor(prop);
      if (actor != null) world.add(_register(actor));
    }
    world.add(PaperGrain());
    wake(0.3);
  }

  /// Set once the reader has moved on to another panel. Timers still
  /// pending in this one (blinks, idle bits) see it and stop rescheduling.
  bool closed = false;

  @override
  void close() {
    closed = true;
    pauseEngine();
  }

  /// Keeps the engine running for at least [seconds] more.
  void wake(double seconds) {
    if (closed) return;
    _awakeUntil = math.max(_awakeUntil, _clock + seconds);
    if (paused) resumeEngine();
  }

  @override
  void update(double dt) {
    super.update(dt);
    _clock += dt;
    if (_clock > _awakeUntil && !_alive) pauseEngine();
  }

  /// Whether anyone here breathes and blinks. Such a panel never sleeps while
  /// it is open, except under reduced motion.
  bool get _alive =>
      !reducedMotion && _actors.values.any((actor) => actor.isAlive);

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    if (isLoaded) wake(0.1);
  }

  /// Runs [action] once the scene has loaded. A new panel's first beat
  /// fires its cues straight away, before its characters exist.
  void _whenReady(void Function() action) {
    if (isLoaded) {
      action();
    } else {
      loaded.then((_) {
        if (!closed) action();
      });
    }
  }

  @override
  void beginBeat(StoryBeat beat) {}

  /// Plays a named cue from the scene: `raju.shrug`, `meter.tap`.
  @override
  void fireCue(String cueId, {bool glow = false}) {
    if (!isLoaded) return _whenReady(() => fireCue(cueId, glow: glow));
    final cue = scene.cues[cueId];
    final actor = cue == null ? null : _actors[cue.target];
    if (cue == null || actor == null) {
      logger.w('Story: cue $cueId has nothing to act on in ${panel.id}');
      return;
    }
    if (glow) actor.glow();
    wake(actor.perform(cue.anim, cue.ms / 1000) + 0.05);
    for (final step in cue.then) {
      async.Timer(Duration(milliseconds: step.after), () {
        if (!closed) fireCue(step.cue);
      });
    }
  }

  /// Moves [speaker]'s lips for up to [seconds], and stills everyone else's.
  @override
  void talk(String speaker, double seconds) {
    if (!isLoaded) return _whenReady(() => talk(speaker, seconds));
    hush();
    if (!reducedMotion) _speaker(speaker)?.talk(seconds);
  }

  /// Gives [speaker]'s mouth the shape of the sound being said, until the
  /// next one, or [hush]. Without it a talking mouth moves by itself.
  @override
  void shapeMouth(String speaker, StoryMouth mouth) {
    if (!isLoaded || reducedMotion) return;
    _speaker(speaker)?.shapeMouth(mouth);
  }

  /// Closes every mouth: nobody is speaking.
  @override
  void hush() {
    for (final speaker in _actors.values.whereType<StorySpeaker>()) {
      speaker.hush();
    }
  }

  StorySpeaker? _speaker(String id) => switch (_actors[id]) {
    final StorySpeaker speaker => speaker,
    _ => null,
  };

  /// Shows [beat]'s picture bubble over its speaker, or clears it.
  @override
  void showBubble(StoryBeat? beat) {
    if (!isLoaded) return _whenReady(() => showBubble(beat));
    _bubble?.removeFromParent();
    _bubble = null;
    final bubble = beat?.bubble;
    final speaker = beat == null ? null : _actors[beat.speaker];
    if (bubble != null && speaker != null) {
      // A small character (the nephew) is a scaled rig: scale its anchor too.
      final anchor =
          speaker.position +
          (speaker.bubbleAnchor..multiply(speaker.scale)) -
          Vector2(0, 4);
      final lean = anchor.x < storyWorldWidth / 2 ? -1.0 : 1.0;
      _bubble = PictureBubble(bubble: bubble, speaker: anchor, lean: lean)
        ..popIn(reducedMotion: reducedMotion);
      world.add(_bubble!);
    }
    wake(0.3);
  }

  late final _staging = StoryStaging(
    panel: panel,
    register: _register,
    actors: _actors,
  );

  T _register<T extends StoryActor>(T actor) {
    _actors[actor.actorId] = actor;
    return actor;
  }
}
