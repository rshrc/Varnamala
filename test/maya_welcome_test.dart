import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:words625/application/audio_controller.dart';
import 'package:words625/di/injection.dart';
import 'package:words625/core/varnamala_art.dart';
import 'package:words625/views/home/mala_welcomes.dart';

class _CountingAudio extends AudioController {
  int calls = 0;
  @override
  Future<void> playMayaCall() async {
    calls++;
  }
}

void main() {
  testWidgets('Maya calls only on a deliberate tap', (tester) async {
    final audio = _CountingAudio();
    getIt.registerSingleton<AudioController>(audio);
    addTearDown(() => getIt.unregister<AudioController>());
    await tester.pumpWidget(
      const MediaQuery(
        data: MediaQueryData(disableAnimations: true),
        child: Center(child: MalaWelcomes()),
      ),
    );
    await tester.pump(const Duration(seconds: 8));
    expect(audio.calls, 0);
    await tester.tap(find.bySemanticsLabel('Hear Maya’s peacock call'));
    expect(audio.calls, 1);
  });

  testWidgets('reduced motion keeps Maya still', (tester) async {
    await tester.pumpWidget(
      const MediaQuery(
        data: MediaQueryData(disableAnimations: true),
        child: Center(child: MalaWelcomes()),
      ),
    );
    expect(
      tester.widget<Image>(find.byType(Image)).image,
      const AssetImage('assets/images/maya_welcome.png'),
    );
  });

  testWidgets('one hello, then only the eyes move', (tester) async {
    await tester.runAsync(VarnamalaArt.load);
    final key = GlobalKey();
    await tester.pumpWidget(
      Center(
        child: RepaintBoundary(key: key, child: const MalaWelcomes()),
      ),
    );
    await tester.runAsync(() async {
      await VarnamalaArt.load();
    });
    await tester.pump();
    await tester.pump();
    expect(find.byType(CustomPaint), findsOneWidget);
    Future<List<int>> frame(String name) async {
      final boundary =
          key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = boundary.toImageSync();
      final pixels = await tester.runAsync(() async {
        final out = Platform.environment['MAYA_FRAMES'];
        if (out != null) {
          final data = await image.toByteData(format: ui.ImageByteFormat.png);
          File('$out/$name.png').writeAsBytesSync(data!.buffer.asUint8List());
        }
        return (await image.toByteData())!.buffer.asUint8List();
      });
      image.dispose();
      return pixels!;
    }

    await tester.pump(const Duration(milliseconds: 350));
    final hello = await frame('hello');
    await tester.pump(const Duration(milliseconds: 1300));
    final resting = await frame('rest');
    expect(hello, isNot(equals(resting)));
    await tester.pump(const Duration(seconds: 4));
    expect(await frame('pause'), equals(resting));
    await tester.pump(const Duration(seconds: 4));
    await tester.pump(const Duration(milliseconds: 82));
    final eyes = await frame('eyes');
    expect(eyes, isNot(equals(resting)));
    expect(eyes.skip(120 * 210 * 4), equals(resting.skip(120 * 210 * 4)));
    await tester.pump(const Duration(milliseconds: 800));
    expect(await frame('return'), equals(resting));
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
