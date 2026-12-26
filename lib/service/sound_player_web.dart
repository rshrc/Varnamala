import 'dart:js_interop';

import 'package:flutter/services.dart';
import 'package:web/web.dart' as web;

/// One context for the app's short effects. Voice playback stays separate.
class SoundPlayer {
  late final _context = web.AudioContext();
  final _clips = <String, Future<web.AudioBuffer>>{};
  web.AudioBufferSourceNode? _active;
  int _request = 0;

  void prepare(String answer) {
    _load(answer).ignore();
    _load('retry').ignore();
  }

  void prepareEffect(String name) => _load(name).ignore();

  Future<web.AudioBuffer> _load(String name) =>
      _clips.putIfAbsent(name, () => _decode(name));

  Future<web.AudioBuffer> _decode(String name) async {
    try {
      final bytes = await rootBundle.load('assets/sounds/$name.mp3');
      // decodeAudioData takes ownership of its ArrayBuffer.
      final data = Uint8List.fromList(Uint8List.sublistView(bytes));
      return await _context.decodeAudioData(data.buffer.toJS).toDart;
    } catch (_) {
      _clips.remove(name);
      rethrow;
    }
  }

  Future<void> play(String name) async {
    final current = ++_request;
    // Resume within the tap, before any asynchronous asset work (Safari).
    if (_context.state != 'running') await _context.resume().toDart;
    final clip = await _load(name);
    if (current != _request) return;
    _active?.stop();
    _active = _context.createBufferSource()
      ..buffer = clip
      ..connect(_context.destination)
      ..start();
  }
}
