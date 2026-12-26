import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import 'package:words625/di/injection.dart';
import 'package:words625/service/locator.dart';
import 'package:words625/service/sound_player.dart'
    if (dart.library.js_interop) 'package:words625/service/sound_player_web.dart';

@injectable
class AudioController {
  static const preferenceKey = 'soundEffects';
  static final _player = SoundPlayer();
  static final _callTimer = Stopwatch();

  static bool get enabled =>
      !getIt.isRegistered<AppPrefs>() ||
      getIt<AppPrefs>().preferences
          .getBool(preferenceKey, defaultValue: true)
          .getValue();

  // The DI factory can return a new controller for each verdict.
  static final _answers = AnswerSounds();

  void prepare({int consecutive = 1}) {
    if (!enabled) return;
    _player.prepare(_answers.peek(consecutive: consecutive));
  }

  Future<void> playCorrect({int consecutive = 1}) async {
    if (!enabled) return;
    await _play(_answers.next(consecutive: consecutive));
    // Matches always pass 1. The fifth-answer flourish is lesson-only.
    prepare(consecutive: consecutive + 1);
  }

  Future<void> playRetry() async {
    await _play('retry');
    prepare();
  }

  void prepareMayaAction(String action) {
    if (enabled) _player.prepareEffect('maya_$action');
  }

  Future<void> playMayaAction(String action) => _play('maya_$action');

  Future<void> playMayaCall() async {
    if (!enabled ||
        (_callTimer.isRunning && _callTimer.elapsedMilliseconds < 1600)) {
      return;
    }
    _callTimer
      ..reset()
      ..start();
    await _play('maya_call');
  }

  Future<void> _play(String name) async {
    if (!enabled) return;
    try {
      await _player.play(name);
    } catch (error) {
      debugPrint('Sound effect $name failed: $error');
    }
  }
}

/// Match Madness always draws short cues. Lesson milestones rotate separately.
class AnswerSounds {
  final _short = _SoundBag('correct_', 16);
  final _long = _SoundBag('streak_', 8);

  _SoundBag _bag(int consecutive) =>
      consecutive > 0 && consecutive % 5 == 0 ? _long : _short;
  String peek({int consecutive = 1}) => _bag(consecutive).peek();
  String next({int consecutive = 1}) => _bag(consecutive).draw();
}

class _SoundBag {
  _SoundBag(this.prefix, this.count);

  final String prefix;
  final int count;
  final _remaining = <int>[];
  int? _last;

  String peek() {
    if (_remaining.isEmpty) {
      _remaining.addAll(List.generate(count, (i) => i + 1));
      _remaining.shuffle();
      if (_remaining.last == _last) {
        _remaining.insert(0, _remaining.removeLast());
      }
    }
    return '$prefix${_remaining.last}';
  }

  String draw() {
    final name = peek();
    _last = _remaining.removeLast();
    return name;
  }
}
