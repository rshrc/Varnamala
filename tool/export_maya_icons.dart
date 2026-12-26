// Run with flutter test tool/export_maya_icons.dart after updating story_cast.riv.
// Render the vector portrait directly onto transparent surfaces. Keep the
// opaque iOS and maskable icons produced by flutter_launcher_icons.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:rive/rive.dart' as rive;
import 'package:words625/core/varnamala_art.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('export transparent Maya icons', () async {
    final file = await VarnamalaArt.load();
    final board = file.artboard('Maya')!;
    final painter = rive.BasicArtboardPainter(fit: rive.Fit.contain)
      ..artboardChanged(board);
    final machine = board.defaultStateMachine()!;
    final model = file
        .defaultArtboardViewModel(board)!
        .createDefaultInstance()!;
    machine.bindViewModelInstance(model);
    model.boolean('showBody')!.value = false;
    model.boolean('_previewBackdrop')!.value = false;
    machine.advanceAndApply(0);
    painter.advance(0);

    Future<void> export(String path, int size, {double scale = 1}) async {
      final recorder = ui.PictureRecorder();
      final canvas = ui.Canvas(recorder);
      final ratio = size / 1024;
      canvas.translate(size / 2, size / 2);
      canvas.scale(ratio * scale);
      canvas.translate(-555, -421);
      canvas.scale(2.26);
      final renderer = rive.Renderer.make(canvas);
      painter.paint(renderer, const ui.Size.square(512), 1);
      renderer.dispose();
      final picture = recorder.endRecording();
      final image = await picture.toImage(size, size);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      await File(path).writeAsBytes(data!.buffer.asUint8List());
      image.dispose();
      picture.dispose();
    }

    await export('assets/images/maya_logo.png', 1024);
    await export('web/favicon.png', 48, scale: 1.1);
    for (final size in [192, 512]) {
      await export('web/icons/Icon-$size.png', size);
    }
    const res = 'android/app/src/main/res';
    await export('$res/drawable-nodpi/maya_launcher.png', 432, scale: .70);
    for (final entry in const {
      'mdpi': 48,
      'hdpi': 72,
      'xhdpi': 96,
      'xxhdpi': 144,
      'xxxhdpi': 192,
    }.entries) {
      await export('$res/mipmap-${entry.key}/launcher_icon.png', entry.value);
    }
    painter.dispose();
    machine.dispose();
    model.dispose();
    board.dispose();
  });
}
