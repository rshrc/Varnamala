import 'package:flutter_test/flutter_test.dart';
import 'package:words625/courses/story.dart';

void main() {
  test('every episode knows its season and its number in it', () {
    for (final series in StoryCatalogue.all) {
      for (final (s, ids) in series.seasons.indexed) {
        for (final (e, id) in ids.indexed) {
          expect(series.placeOf(id), (
            season: s + 1,
            episode: e + 1,
          ), reason: '${series.id} $id');
        }
      }
      expect(series.placeOf('s9e99'), isNull);
    }
  });

  test('each series names its own seasons', () {
    expect(StoryCatalogue.devInTheCity.seasonName(1), 'Season one');
    expect(StoryCatalogue.devInTheCity.seasonName(2), 'Season two: The Lake');
    expect(
      StoryCatalogue.riyaInChennai.seasonName(2),
      'Season two: The Street Library',
    );
    // The Lake is Dev's season. It must not head anyone else's.
    expect(StoryCatalogue.meeraInKochi.seasonName(2), 'Season two');
  });
}
