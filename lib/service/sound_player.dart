import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

class SoundPlayer {
  final _other = _Cue();
  final _retry = _Cue();
  final _correct = [_Cue(), _Cue()];
  int _next = 0;
  _Cue? _active;
  int _request = 0;

  void prepare(String answer) {
    unawaited(_correct[_next].load(answer));
    unawaited(_retry.load('retry'));
  }

  void prepareEffect(String name) {
    unawaited(_other.load(name));
  }

  Future<void> play(String name) async {
    final current = ++_request;
    final cue = switch (name) {
      'retry' => _retry,
      _ when name.startsWith('maya_') => _other,
      _ => _correct[_next],
    };
    if (cue == _correct[_next]) _next = 1 - _next;
    final previous = _active;
    _active = cue;
    if (previous != null && previous.player.state == PlayerState.playing) {
      await previous.player.stop();
    }
    if (current != _request || !await cue.load(name)) return;
    if (current == _request) await cue.player.resume();
  }
}

// Two alternating slots let the current note ring out while the next loads.
class _Cue {
  late final player = AudioPlayer();
  String? _name;
  Future<bool> _ready = Future.value(false);

  Future<bool> load(String name) {
    if (_name == name) return _ready;
    _name = name;
    return _ready = _ready.then((_) async {
      try {
        await player.setReleaseMode(ReleaseMode.stop);
        await player.setSource(AssetSource('sounds/$name.mp3'));
        return true;
      } catch (error) {
        if (_name == name) _name = null;
        debugPrint('Could not load $name: $error');
        return false;
      }
    });
  }
}
