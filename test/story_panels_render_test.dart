import 'package:words625/views/story/scene/rive/story_rive_cast.dart';

import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:words625/courses/story.dart';
import 'package:words625/views/story/scene/engine/story_palette.dart';

/// Every panel of every episode loads and draws its first frame.
///
/// With `STORY_SNAPSHOTS=<dir>` it also saves each frame as
/// `<dir>/<episode>-<panel>.png`, so a refactor of the art can be checked
/// pixel for pixel against a run from before it:
///
///   STORY_SNAPSHOTS=/tmp/before flutter test test/story_panels_render_test.dart
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final out = Platform.environment['STORY_SNAPSHOTS'];

  testWidgets('every story panel renders', (tester) async {
    await tester.runAsync(() async {
      final repository = StoryRepository();
      var drawn = 0;
      var placements = 0;
      final castIds = <String>{};
      for (final series in StoryCatalogue.all) {
        for (final episode in series.episodes) {
          final story = await repository.load(
            series: series.id,
            episode: episode,
            lang: series.tellings.first,
          );
          for (final panel in story.scene.panels) {
            final cast = StoryRiveCast(scene: story.scene, panel: panel);
            await cast.ready;
            for (final p in panel.characters) {
              placements++;
              castIds.add(p.id);
              if (p.id == 'cow') {
                expect(cast.arrival?.panel == 'signal' || cast.hasCow, isTrue);
              } else {
                final actor = cast.actors[p.id]!;
                if (cast.arrival == null && p.pose == 'in_auto_back') {
                  expect(
                    actor.stage.model.enumerator('passenger')!.value,
                    p.id,
                  );
                }
                if (cast.arrival == null && !p.pose.startsWith('in_auto')) {
                  expect(
                    actor.stage.model.enumerator('character')!.value,
                    p.id,
                  );
                }
              }
            }

            cast.update(0);

            final recorder = ui.PictureRecorder();
            cast.render(ui.Canvas(recorder));
            final image = await recorder.endRecording().toImage(
              storyWorldWidth.toInt(),
              storyWorldHeight.toInt(),
            );
            final png = await image.toByteData(format: ui.ImageByteFormat.png);
            expect(png, isNotNull, reason: '$episode ${panel.id}');
            if (out != null) {
              File('$out/${series.id}-$episode-${panel.id}.png')
                ..createSync(recursive: true)
                ..writeAsBytesSync(png!.buffer.asUint8List());
            }
            cast.close();
            drawn++;
          }
        }
      }
      // Every panel of every series, everyone placed in it.
      expect(drawn, 546);
      expect(placements, 1379);
      expect(castIds, hasLength(71));
    });
  });
}
