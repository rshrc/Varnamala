import 'package:words625/views/story/scene/rive/story_rive_cast.dart';
import 'package:words625/views/story/scene/story_stage.dart';

import 'dart:ui' as ui;

import 'package:flame/components.dart';
import 'package:flame_test/flame_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:words625/courses/story.dart';
import 'package:words625/views/story/scene/engine/story_palette.dart';
import 'package:words625/views/story/scene/story_panel_game.dart';
import 'package:words625/views/story/scene/staging/story_backdrops.dart';

/// Every beat of every episode of every series, played on its panel: the
/// bubble shown, every cue it fires (on start, on its words, on end) run,
/// the speaker's lips moved, and three seconds of frames updated and drawn.
///
/// story_panels_render_test.dart proves each panel's first frame draws; this
/// proves the animation does: a move a rig cannot perform, a cue naming a
/// prop that throws mid-effect, or a frame that fails to draw while a
/// character is mid-gesture all fail here.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  for (final series in StoryCatalogue.all) {
    testWidgets('every ${series.id} beat plays its cues and draws', (
      tester,
    ) async {
      await tester.runAsync(() async {
        final repository = StoryRepository();
        var played = 0;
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
            } else {
              final legacy = await initializeGame(
                () => StoryPanelGame(scene: story.scene, panel: panel),
              );
              legacy.onGameResize(Vector2(storyWorldWidth, storyWorldHeight));
              await legacy.ready();
              game = legacy;
            }

            for (final beat in story.scene.beatsIn(panel.id)) {
              final where = '${series.id} $episode ${panel.id} ${beat.id}';
              try {
                game.beginBeat(beat);
                game.showBubble(beat);
                for (final cue in beat.onStart) {
                  game.fireCue(cue);
                }
                for (final token in story.telling.lines[beat.id]!.tokens) {
                  final cue = token.cue;
                  if (cue != null) game.fireCue(cue, glow: true);
                }
                if (!beat.isNarration) game.talk(beat.speaker, 1);
                for (var frame = 0; frame < 90; frame++) {
                  game.update(1 / 30);
                  final recorder = ui.PictureRecorder();
                  game.render(ui.Canvas(recorder));
                  recorder.endRecording().dispose();
                }
                game.hush();
                for (final cue in beat.onEnd) {
                  game.fireCue(cue);
                }
                game.update(1 / 30);
              } catch (error) {
                fail('$where: $error');
              }
              played++;
            }
            game.close();
          }
        }
        expect(played, greaterThan(series.episodes.length));
      });
    });
  }
}
