import 'package:words625/views/story/scene/rive/story_rive_cast.dart';
import 'package:words625/views/story/scene/story_stage.dart';

import 'dart:io';
import 'dart:ui' as ui;

import 'package:flame/components.dart';
import 'package:flame_test/flame_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:words625/courses/story.dart';
import 'package:words625/views/story/scene/engine/story_palette.dart';
import 'package:words625/views/story/scene/story_panel_game.dart';
import 'package:words625/views/story/scene/staging/story_backdrops.dart';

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
      var rivePanels = 0;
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
            if (!StoryRiveCast.supports(story.scene) &&
                !storyDrawnBackdrops.contains(panel.background))
              continue;
            final StoryStage game;
            if (StoryRiveCast.supports(story.scene)) {
              final cast = StoryRiveCast(scene: story.scene, panel: panel);
              await cast.ready;
              game = cast;
              rivePanels++;
              for (final p in panel.characters) {
                placements++;
                castIds.add(p.id);
                if (p.id == 'cow') {
                  expect(cast.arrival?.panel, 'signal');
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
            } else {
              final legacy = await initializeGame(
                () => StoryPanelGame(scene: story.scene, panel: panel),
              );
              legacy.onGameResize(Vector2(storyWorldWidth, storyWorldHeight));
              await legacy.ready();
              game = legacy;
            }

            game.update(0);

            final recorder = ui.PictureRecorder();
            game.render(ui.Canvas(recorder));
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
            game.close();
            drawn++;
          }
        }
      }
      expect(rivePanels, 104);
      expect(placements, 259);
      expect(castIds, hasLength(12));
      expect(
        drawn,
        greaterThan(StoryCatalogue.all.expand((s) => s.episodes).length),
      );
    });
  });
}
