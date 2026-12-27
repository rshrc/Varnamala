import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:rive/rive.dart' as rive;
import 'package:words625/core/varnamala_art.dart';
import 'package:words625/domain/story.dart';

import '../story_stage.dart';
import '../bubbles/bubble_icons.dart';
import '../engine/story_mouth.dart';
import 'story_arrival.dart';
import 'story_expression.dart';
import 'story_ride.dart';
import 'story_rive_actor.dart';
import 'story_rive_controls.dart';
import 'story_rive_driver.dart';
import 'story_rive_stage.dart';

part 'story_rive_staging.dart';
part 'story_rive_lake.dart';
part 'story_rive_street.dart';
part 'story_rive_turns.dart';
part 'story_rive_series.dart';
part 'story_rive_chennai.dart';
part 'story_rive_kochi.dart';
part 'story_rive_odisha.dart';
part 'story_rive_hyderabad.dart';

/// The reader owns the timeline. Artboards are private to each panel so the
/// outgoing frame stays intact during a crossfade.
class StoryRiveCast extends ChangeNotifier implements StoryStage {
  StoryRiveCast({
    required this.scene,
    required this.panel,
    this.reducedMotion = false,
  }) {
    ready = _load();
  }

  /// The series drawn in Rive. The Kannada and Hindi tellings of Dev in the
  /// City share panel IDs, actors, poses and cue targets. A series joins only
  /// once its panels have been checked in an exported cast file; until then it
  /// keeps the Flame scene.
  static const riveSeries = {'dev-in-the-city'};
  static bool supports(StoryScene scene) => riveSeries.contains(scene.series);
  final StoryScene scene;
  final StoryPanel panel;
  @override
  bool reducedMotion;
  late final Future<void> ready;
  late final rive.File _file;
  final actors = <String, StoryRiveActor>{};
  final _portraits = <StoryRiveStage>[];
  bool _dirty = true;
  final _boards = <String, rive.Artboard>{};
  StoryArrival? arrival;

  /// A cow standing in a junction outside the Kannada arrival composite.
  StoryRiveStage? _cow;

  /// The street going by, while somebody rides in the auto.
  StoryRide? ride;
  final _waiting = <VoidCallback>[];
  final _timers = <Timer>[];
  final _effects = <String, String>{};
  final _starts = <String, double>{};
  StoryBeat? _bubble;
  bool _loaded = false, _closed = false;
  int _views = 0;
  double _time = 0, _pulse = 0;
  Size _size = const Size(400, 260);
  String get _set => panel.background.substring(3);
  bool _has(String name) => panel.props.any((p) => p.id == name);
  double _age(String name) => _time - (_starts[name] ?? -100);
  Iterable<StoryRiveStage> get stages =>
      actors.values.map((a) => a.stage).toSet();

  Future<void> _load() async {
    _file = await VarnamalaArt.load();
    if (_closed) return;
    if (_dev && scene.id == 's1e01') {
      final first = arrival = StoryArrival.open(_file, panel)!;
      for (final a in first.actors) {
        actors[a.actorId] = a;
      }
    } else {
      for (final p in panel.characters) {
        _place(p);
      }
      _faceOpening();
      ride = _rideFor(panel);
    }
    if (_has('poster') || _has('speaker')) {
      for (final name in ['neta', if (_has('poster')) 'dev']) {
        _portraits.add(
          StoryRiveStage.open(
            _file,
            'Hero',
            at: Offset(
              _has('speaker')
                  ? 200
                  : name == 'dev'
                  ? 231
                  : 169,
              47,
            ),
            origin: const Offset(300, 267),
            zoom: .204,
            look: {
              'character': name,
              'facing': name == 'dev' ? 'left' : 'right',
              'hasPhone': false,
              'hasLaptop': false,
              'hasBackpack': false,
              'hasCard': false,
              '_previewBackdrop': false,
            },
          )!,
        );
      }
    }
    _loaded = true;

    for (final call in _waiting) {
      call();
    }
    _waiting.clear();
    update(0);
  }

  void _run(VoidCallback call) {
    if (_closed) return;
    _dirty = true;
    if (_loaded) {
      call();
    } else {
      _waiting.add(call);
    }
  }

  @override
  void beginBeat(StoryBeat beat) => _run(() {
    if (arrival != null) {
      arrival!.direct(beat, actors.values);
      return;
    }
    _faceEachOther(beat);
    if (ride != null) _rideTo(beat);
    final face = switch (beat.delivery) {
      'shocked' => StoryExpression.startled,
      'firm' || 'annoyed' || 'stern' => StoryExpression.firm,
      'wary' || 'weary' || 'sheepish' => StoryExpression.wary,
      'sly' || 'smug' => StoryExpression.skeptical,
      'happy' || 'amused' || 'breezy' || 'proud' => StoryExpression.amused,
      _ => StoryExpression.listening,
    };
    for (final a in actors.values) {
      a.holdExpression(
        a.actorId == beat.speaker
            ? face
            : face == StoryExpression.firm
            ? StoryExpression.wary
            : StoryExpression.listening,
      );
    }
  });
  @override
  void talk(String speaker, double seconds) => _run(() {
    hush();
    if (!reducedMotion) actors[speaker]?.talk(seconds);
  });
  @override
  void shapeMouth(String speaker, StoryMouth mouth) => _run(() {
    if (!reducedMotion) actors[speaker]?.shapeMouth(mouth);
  });
  @override
  void hush() => _run(() {
    for (final a in actors.values) {
      a.hush();
    }
  });
  @override
  void showBubble(StoryBeat? beat) {
    _bubble = beat;
    _dirty = true;
  }

  @override
  void fireCue(String cueId, {bool glow = false}) => _run(() {
    final c = scene.cues[cueId];
    if (c == null) return;
    final actor = actors[c.target];
    _trigger(c.target, c.anim, c.ms / 1000);
    if (glow && actor != null && !reducedMotion) {
      _starts['glow.${c.target}'] = _time;
    }
    for (final next in c.then) {
      _timers.add(
        Timer(Duration(milliseconds: next.after), () => fireCue(next.cue)),
      );
    }
  });
  void _trigger(String target, String anim, double seconds) {
    if (anim == 'bowl') {
      _effects.remove('wicket');
      _starts.remove('ball');
    }
    _effects[target] = anim;
    _dirty = true;
    _starts[target] = reducedMotion ? _time - 10 : _time;
    final actor = actors[target];
    if (actor != null) {
      actor.reducedMotion = reducedMotion;
      actor.perform(anim, seconds);
      return;
    }
    if (target == 'cow' && _cow != null) {
      _cow!.set(anim == 'walk_off' ? 'walk' : 'look', true);
      return;
    }
    final board = arrival?.stage;
    if (board == null) return;
    switch (anim) {
      case 'bustle':
        board.set('bus', true);
      case 'tap_glow':
        board.set('meterGlow', true);
        _pulse = seconds;
      case 'show_broken':
        board.set('meterBroken', true);
      case 'go_green':
        board.set('green', true);
      case 'look' || 'chew':
        board.set('cowLook', anim == 'look');
      case 'walk_off':
        board.set('cowLeave', true);
    }
  }

  @override
  bool tapScene(Offset point) {
    if (!_loaded || _closed || reducedMotion) return false;
    final p = Offset(
      point.dx * 400 / _size.width,
      point.dy * 260 / _size.height,
    );
    if (arrival != null) return arrival!.tap(p);
    return _hit(p);
  }

  @override
  void update(double dt) {
    if (!_loaded || _closed) return;
    if (reducedMotion && !_dirty) return;
    _dirty = false;
    _time += dt;
    if (_pulse > 0 && (_pulse -= dt) <= 0) {
      arrival?.stage.set('meterGlow', false);
    }
    if (!reducedMotion) ride?.advance(dt);
    for (final a in actors.values) {
      a.update(dt);
    }
    for (final s in [...stages, ?_cow]) {
      if (reducedMotion) {
        for (var i = 0; i < 12; i++) {
          s.settle();
        }
      } else {
        s.stateMachine.advanceAndApply(dt);
      }
    }
    notifyListeners();
  }

  @override
  void render(Canvas canvas) {
    if (!_loaded) return;
    canvas.save();
    canvas.clipRect(const Rect.fromLTWH(0, 0, 400, 260));
    if (arrival == null) _back(canvas);
    for (final stage in stages) {
      canvas.save();
      if (arrival == null) _offset(canvas, stage);
      stage.draw(canvas);
      canvas.restore();
    }
    if (arrival == null) _front(canvas);
    for (final a in actors.values) {
      if (_age('glow.${a.actorId}') < .45) {
        _burst(canvas, a.position.dx, a.position.dy - a.headHeight * .58, 44);
      }
    }
    final b = _bubble?.bubble;
    final speaker = actors[_bubble?.speaker];
    if (b != null && speaker != null) _drawBubble(canvas, b, speaker);
    canvas.restore();
  }

  void _drawBubble(Canvas c, StoryBubble b, StoryRiveActor a) {
    final digits = TextPainter(
      text: TextSpan(
        text: b.digits ?? '',
        style: const TextStyle(
          color: Color(0xff272746),
          fontWeight: FontWeight.w800,
          fontSize: 17,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final w = 16 + digits.width + 27 * b.icons.length;
    final x = (a.position.dx - w / 2).clamp(4.0, 396.0 - w);
    final y = math.max(5.0, a.position.dy - a.headHeight - 44);
    c.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(x, y, w, 37),
        const Radius.circular(16),
      ),
      Paint()..color = Colors.white,
    );
    var left = x + 8;
    for (final icon in b.icons) {
      drawBubbleIcon(c, icon, Rect.fromLTWH(left, y + 6, 24, 24));
      left += 27;
    }
    digits.paint(c, Offset(left, y + (37 - digits.height) / 2));
    digits.dispose();
  }

  @override
  void close() {
    if (_closed) return;
    _closed = true;
    for (final t in _timers) {
      t.cancel();
    }
    _waiting.clear();
    if (_views == 0) dispose();
  }

  @override
  void dispose() {
    for (final stage in [...stages, ..._portraits, ?_cow]) {
      stage.dispose();
    }
    for (final board in _boards.values) {
      board.dispose();
    }
    super.dispose();
  }
}

class RivePanel extends StatefulWidget {
  const RivePanel(this.cast, {super.key});
  final StoryRiveCast cast;
  @override
  State<RivePanel> createState() => _PanelState();
}

class _PanelState extends State<RivePanel> with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  Duration _last = Duration.zero;
  @override
  void initState() {
    super.initState();
    widget.cast._views++;
    _ticker = createTicker((elapsed) {
      final dt = (elapsed - _last).inMicroseconds / 1e6;
      if (widget.cast.reducedMotion && dt < .15) return;
      _last = elapsed;
      widget.cast.update(dt.clamp(0.0, .2));
    })..start();
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<void>(
    future: widget.cast.ready,
    builder: (context, snapshot) {
      if (snapshot.hasError) {
        return const Center(child: Text('Couldn’t load the scene'));
      }
      if (snapshot.connectionState != ConnectionState.done) {
        return const Center(child: CircularProgressIndicator());
      }
      return RepaintBoundary(
        child: CustomPaint(
          size: Size.infinite,
          painter: _PanelPainter(widget.cast),
        ),
      );
    },
  );
  @override
  void dispose() {
    _ticker.dispose();
    final cast = widget.cast;
    if (--cast._views == 0 && cast._closed) cast.dispose();
    super.dispose();
  }
}

class _PanelPainter extends CustomPainter {
  _PanelPainter(this.cast) : super(repaint: cast);
  final StoryRiveCast cast;
  @override
  void paint(Canvas canvas, Size size) {
    cast._size = size;
    canvas.save();
    canvas.scale(size.width / 400, size.height / 260);
    cast.render(canvas);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_PanelPainter old) => cast != old.cast;
}
