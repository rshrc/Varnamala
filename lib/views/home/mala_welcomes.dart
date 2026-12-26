import 'dart:async';
import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:rive/rive.dart' as rive;
import 'package:words625/application/audio_controller.dart';
import 'package:words625/di/injection.dart';
import 'package:words625/core/varnamala_art.dart';

class MalaWelcomes extends StatelessWidget {
  const MalaWelcomes({super.key});

  static final _still = Image.asset(
    'assets/images/maya_welcome.png',
    width: 210,
    height: 210,
    excludeFromSemantics: true,
  );

  @override
  Widget build(BuildContext context) {
    final greeting = MediaQuery.disableAnimationsOf(context)
        ? _still
        : const _Greeting();
    if (!AudioController.enabled) return greeting;
    return Semantics(
      button: true,
      textDirection: Directionality.maybeOf(context) ?? TextDirection.ltr,
      label: 'Hear Maya’s peacock call',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => getIt<AudioController>().playMayaCall(),
        child: greeting,
      ),
    );
  }
}

class _Greeting extends StatefulWidget {
  const _Greeting();

  @override
  State<_Greeting> createState() => _GreetingState();
}

class _GreetingState extends State<_Greeting>
    with SingleTickerProviderStateMixin {
  final _random = Random();
  late final _clock = AnimationController(vsync: this);
  _WelcomePainter? _maya;
  Timer? _next;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final file = await VarnamalaArt.load();
      if (!mounted) return;
      final maya = _WelcomePainter(file, _clock);
      setState(() => _maya = maya);
      _clock.duration = const Duration(milliseconds: 1600);
      _clock.forward().whenComplete(() {
        maya.finishWave();
        _rest();
      });
    } catch (error, stack) {
      debugPrint('Maya greeting unavailable: $error\n$stack');
    }
  }

  void _rest() {
    _next = Timer(Duration(milliseconds: 4300 + _random.nextInt(3700)), () {
      // Most pauses end with just a blink. A glance moves about two pixels.
      final glance = _random.nextInt(4) == 0;
      _maya!.gaze = glance ? (_random.nextBool() ? 4 : -4) : 0;
      _clock.duration = Duration(milliseconds: glance ? 780 : 165);
      _clock.forward(from: 0).whenComplete(_rest);
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_maya == null) return MalaWelcomes._still;
    return RepaintBoundary(
      child: CustomPaint(size: const Size.square(210), painter: _maya),
    );
  }

  @override
  void dispose() {
    _next?.cancel();
    _clock.dispose();
    _maya?.dispose();
    super.dispose();
  }
}

/// Keep the final wave pose between expressions. Only the eyes move after it.
class _WelcomePainter extends CustomPainter {
  _WelcomePainter(rive.File file, this.clock)
    : board = file.artboard('Maya')!,
      super(repaint: clock) {
    painter.artboardChanged(board);
    machine = board.defaultStateMachine()!;
    model = file.defaultArtboardViewModel(board)!.createDefaultInstance()!;
    machine.bindViewModelInstance(model);
    model.enumerator('action')!.value = 'wave';
    machine.advanceAndApply(0);
    for (final side in ['R', 'L']) {
      eyes.add(board.component('eye_$side')!);
      pupils.add(board.component('gaze_$side')!);
    }
  }

  final Animation<double> clock;
  final rive.Artboard board;
  final painter = rive.BasicArtboardPainter(fit: rive.Fit.contain);
  late final rive.StateMachine machine;
  late final rive.ViewModelInstance model;
  double elapsed = 0;
  void advanceWave(double progress) {
    final target = progress * 1.6;
    machine.advanceAndApply(target - elapsed);
    elapsed = target;
  }

  final eyes = <rive.Component>[];
  final pupils = <rive.Component>[];
  bool waving = true;
  double gaze = 0;

  void finishWave() {
    advanceWave(1);
    waving = false;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final t = clock.value;
    if (waving) {
      advanceWave(t);
    } else {
      final openness = gaze == 0 ? 1 - .92 * sin(pi * t) : 1.0;
      final offset =
          gaze * Curves.easeInOut.transform(min(1.0, min(t, 1 - t) * 4));
      for (final eye in eyes) {
        eye.scaleY = openness;
      }
      for (final pupil in pupils) {
        pupil.x = offset;
      }
    }
    painter.advance(0);
    canvas.save();
    final renderer = rive.Renderer.make(canvas);
    try {
      painter.paint(renderer, size, 1);
    } finally {
      renderer.dispose();
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_WelcomePainter oldDelegate) => oldDelegate.board != board;

  void dispose() {
    for (final node in [...eyes, ...pupils]) {
      node.dispose();
    }
    painter.dispose();
    machine.dispose();
    model.dispose();
    board.dispose();
  }
}
