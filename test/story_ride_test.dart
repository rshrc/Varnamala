import 'package:flutter_test/flutter_test.dart';
import 'package:words625/courses/story.dart';
import 'package:words625/views/story/scene/rive/story_ride.dart';
import 'package:words625/views/story/scene/rive/story_rive_cast.dart';

void main() {
  Future<StoryRiveCast> open(String episode, String panel) async {
    final story = await StoryRepository().load(
      series: 'dev-in-the-city',
      episode: episode,
      lang: 'kn',
    );
    final cast = StoryRiveCast(
      scene: story.scene,
      panel: story.scene.panels.firstWhere((p) => p.id == panel),
    );
    await cast.ready;
    return cast;
  }

  void begin(StoryRiveCast cast, String beat) => cast.beginBeat(
    cast.scene.beatsIn(cast.panel.id).firstWhere((b) => b.id == beat),
  );

  testWidgets('someone in the middle faces whoever they talk to', (
    tester,
  ) async {
    await tester.runAsync(() async {
      // Dev on her left, Raju in the auto on her right.
      final cast = await open('s2e01', 'p1');
      String facing(String id) =>
          cast.actors[id]!.stage.model.enumerator('facing')!.value;

      expect(facing('amma'), 'left', reason: 'she has come to see Dev');
      begin(cast, 'b03');
      expect(facing('amma'), 'left', reason: '"Dev! My boy!"');
      expect(facing('dev'), 'right');
      begin(cast, 'b06');
      expect(facing('amma'), 'right', reason: 'Raju says hello');
      begin(cast, 'b07');
      expect(facing('amma'), 'left', reason: 'she whispers to Dev');
      begin(cast, 'b10');
      expect(facing('amma'), 'right', reason: 'she insists on paying Raju');
      cast.close();
    });
  });

  testWidgets('the street goes by, and stops at the poster', (tester) async {
    await tester.runAsync(() async {
      final cast = await open('s2e01', 'p2');
      final ride = cast.ride!;
      begin(cast, 'b13');
      cast.update(1);
      expect(ride.road, greaterThan(50));
      expect(ride.hoarding, lessThan(-200), reason: 'not in sight yet');

      begin(cast, 'b18');
      for (var i = 0; i < 60 * 8; i++) {
        cast.update(1 / 60);
      }
      expect(ride.stopped, isTrue);
      expect(ride.hoarding, 0);

      // Going back in the story sets the auto moving again.
      final parked = ride.road;
      begin(cast, 'b14');
      cast.update(1);
      expect(ride.road, greaterThan(parked));
      cast.close();
    });
  });

  testWidgets('a parked auto has no ride', (tester) async {
    await tester.runAsync(() async {
      final cast = await open('s2e01', 'p1');
      expect(cast.ride, isNull);
      cast.close();
    });
  });

  test('hoardings keep coming on a street without a stop', () {
    final ride = StoryRide(pace: 1);
    expect(ride.hoarding, 0);
    var passes = 0;
    var last = 0.0;
    for (var i = 0; i < 60 * 40; i++) {
      ride.advance(1 / 60);
      if (ride.hoarding < last) passes++;
      last = ride.hoarding;
    }
    expect(passes, 2);
  });
}
