import 'package:flutter_test/flutter_test.dart';
import 'package:words625/courses/story.dart';
import 'package:words625/views/story/scene/engine/story_mouth.dart';
import 'package:words625/views/story/scene/rive/story_rive_cast.dart';

void main() {
  testWidgets('Arrival binds the shipped Rive file to all four panels', (
    tester,
  ) async {
    await tester.runAsync(() async {
      final story = await StoryRepository().load(
        series: 'dev-in-the-city',
        episode: 's1e01',
        lang: 'kn',
      );
      final scene = story.scene;
      expect(scene.panels.expand((p) => scene.beatsIn(p.id)), hasLength(37));
      for (final panel in scene.panels) {
        final game = StoryRiveCast(scene: scene, panel: panel);
        try {
          await game.ready;
          final model = game.arrival!.stage.model;
          expect(
            model.enumerator('panel')!.value,
            panel.background.substring(3),
          );
          game.talk('dev', 1);
          game.shapeMouth('dev', StoryMouth.a);
          expect(model.enumerator('devMouth')!.value, 'a');
          game.hush();
          void begin(String id) => game.beginBeat(
            scene.beatsIn(panel.id).singleWhere((beat) => beat.id == id),
          );
          String? value(String key) => model.enumerator(key)!.value;
          switch (panel.id) {
            case 'p1':
              game.fireCue('crowd.bustle');
              expect(model.boolean('bus')!.value, isTrue);
            case 'p2':
              begin('b10');
              game.talk('dev', 1);
              game.shapeMouth('dev', StoryMouth.o);
              expect(value('devMouth'), 'o');
              game.hush();
              expect(value('devMouth'), 'closed');
              expect(value('devEmotion'), 'angry');
              begin('b11');
              game.talk('raju', 1);
              expect(value('devMouth'), 'closed');
              expect(value('devEmotion'), 'angry');
              game.hush();
              expect(value('driverEmotion'), 'happy');
              begin('b12');
              game.talk('raju', 0.1);
              game.update(0.2);
              expect(value('driverMouth'), 'closed');
              expect(game.tapScene(const Offset(260, 40)), isTrue);
              game.update(1 / 60);
              expect(model.boolean('teaAd')!.value, isTrue);
              game.fireCue('meter.tap');
              expect(model.boolean('meterGlow')!.value, isTrue);
              game.update(0.5);
              expect(model.boolean('meterGlow')!.value, isFalse);
            case 'p3':
              game.fireCue('raju.shoo');
              expect(model.enumerator('driverFacing')!.value, 'right');
              game.update(2.6);
              expect(model.enumerator('driverFacing')!.value, 'left');
              game.fireCue('signal.green');
              expect(model.boolean('green')!.value, isTrue);
              expect(model.boolean('cowLeave')!.value, isFalse);
              game.fireCue('cow.leave');
              expect(model.boolean('cowLeave')!.value, isTrue);
            case 'p4':
              begin('b31');
              game.talk('landlady', 1);
              game.hush();
              expect(value('landladyMouth'), 'closed');
              expect(value('devEmotion'), 'sad');
              begin('b36');
              game.fireCue('landlady.smile');
              game.update(2.2);
              expect(value('landladyEmotion'), 'happy');
              expect(value('landladyMouth'), 'auto');
              begin('b31');
              expect(value('landladyMouth'), 'closed');
              begin('b37');
              expect(value('devEmotion'), 'neutral');
              game.fireCue('landlady.ten');
              expect(model.enumerator('landladyAction')!.value, 'hold_up_ten');
              game.fireCue('dev.bag_drop');
              expect(value('devEmotion'), 'shock');
              expect(model.enumerator('bag')!.value, 'ground');
          }
        } finally {
          game.close();
        }
      }
    });
  });
}
