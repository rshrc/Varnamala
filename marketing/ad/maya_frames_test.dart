// Renders Maya's actions as transparent PNG sequences for the ad, through
// the app's own Rive runtime: web runtimes refuse the scripts her file
// carries, and draw a watermark instead of her.
//
//   flutter test marketing/ad/maya_frames_test.dart
//
// Writes marketing/ad/build/maya/<action>/0000.png ..., 60 frames a second.
import 'dart:io';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:rive/rive.dart' as rive;
import 'package:words625/core/varnamala_art.dart';

const size = 640;
const fps = 60;

/// Each action and how long to render it, in seconds.
const actions = {
  'idle': 2.0,
  'wave': 2.4,
  'correct': 2.0,
  'league_up': 2.4,
  'xp_spin': 2.4,
  'match_madness': 2.4,
  'fire': 2.4,
  'glasses': 2.4,
  'super_call': 3.0,
  'fly': 2.4,
  'spin': 2.0,
  'biceps': 2.4,
  'weights': 2.4,
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Maya, every action the ad uses', () async {
    final file = await VarnamalaArt.load();
    final out = Platform.environment['MAYA_DIR'] ?? 'marketing/ad/build/maya';
    for (final MapEntry(key: action, value: seconds) in actions.entries) {
      final board = file.artboard('Maya')!;
      final painter = rive.BasicArtboardPainter(fit: rive.Fit.contain)
        ..artboardChanged(board);
      final machine = board.defaultStateMachine()!;
      final model = file.defaultArtboardViewModel(board)!.createDefaultInstance()!;
      machine.bindViewModelInstance(model);
      model.enumerator('action')!.value = action;
      machine.advanceAndApply(0);

      final dir = Directory('$out/$action')..createSync(recursive: true);
      final frames = (seconds * fps).round();
      for (var i = 0; i < frames; i++) {
        if (i > 0) machine.advanceAndApply(1 / fps);
        painter.advance(0);
        final recorder = ui.PictureRecorder();
        final canvas = ui.Canvas(recorder);
        final renderer = rive.Renderer.make(canvas);
        painter.paint(renderer, const ui.Size.square(size + .0), 1);
        renderer.dispose();
        final image = await recorder.endRecording().toImage(size, size);
        final png = await image.toByteData(format: ui.ImageByteFormat.png);
        image.dispose();
        File('${dir.path}/${i.toString().padLeft(4, '0')}.png')
            .writeAsBytesSync(png!.buffer.asUint8List());
      }
      // ignore: avoid_print
      print('$action: $frames frames');
      expect(max(frames, 1), frames);
    }
  });
}
