import 'package:words625/courses/story/story_series.dart';

/// Every story series, and every episode of each, season by season. Each
/// language's stories are set in its own city with its own newcomer, so a
/// telling belongs to exactly one series.
abstract final class StoryCatalogue {
  static const devInTheCity = StorySeries(
    id: 'dev-in-the-city',
    title: 'Dev in the City',
    hero: 'Dev',
    city: 'the city',
    tellings: ['kn', 'hi'],
    seasons: [
      [
        's1e01',
        's1e02',
        's1e03',
        's1e04',
        's1e05',
        's1e06',
        's1e07',
        's1e08',
        's1e09',
        's1e10',
      ],
      // The Lake.
      [
        's2e01',
        's2e02',
        's2e03',
        's2e04',
        's2e05',
        's2e06',
        's2e07',
        's2e08',
        's2e09',
        's2e10',
      ],
    ],
    seasonTitles: [null, 'The Lake'],
  );

  /// The Tamil series: Riya, from Indore, and Lakshmi aunty downstairs.
  static const riyaInChennai = StorySeries(
    id: 'riya-in-chennai',
    title: 'Riya in Chennai',
    hero: 'Riya',
    city: 'Chennai',
    tellings: ['ta'],
    seasons: [
      [
        's1e01',
        's1e02',
        's1e03',
        's1e04',
        's1e05',
        's1e06',
        's1e07',
        's1e08',
        's1e09',
        's1e10',
      ],
      // The street library.
      [
        's2e01',
        's2e02',
        's2e03',
        's2e04',
        's2e05',
        's2e06',
        's2e07',
        's2e08',
        's2e09',
        's2e10',
      ],
    ],
    seasonTitles: [null, 'The Street Library'],
  );

  static const meeraInKochi = StorySeries(
    id: 'meera-in-kochi',
    title: 'Meera in Kochi',
    hero: 'Meera',
    city: 'Kochi',
    tellings: ['ml'],
    seasons: [
      [
        's1e01',
        's1e02',
        's1e03',
        's1e04',
        's1e05',
        's1e06',
        's1e07',
        's1e08',
        's1e09',
        's1e10',
      ],
      [
        's2e01',
        's2e02',
        's2e03',
        's2e04',
        's2e05',
        's2e06',
        's2e07',
        's2e08',
        's2e09',
        's2e10',
      ],
    ],
  );

  static const souravInBhubaneswar = StorySeries(
    id: 'sourav-in-bhubaneswar',
    title: 'Sourav in Bhubaneswar',
    hero: 'Sourav',
    city: 'Bhubaneswar',
    tellings: ['or'],
    seasons: [
      [
        's1e01',
        's1e02',
        's1e03',
        's1e04',
        's1e05',
        's1e06',
        's1e07',
        's1e08',
        's1e09',
        's1e10',
      ],
    ],
  );

  /// Episodes are listed as their scenes are recorded.
  static const simranInHyderabad = StorySeries(
    id: 'simran-in-hyderabad',
    title: 'Simran in Hyderabad',
    hero: 'Simran',
    city: 'Hyderabad',
    tellings: ['te'],
    seasons: [
      ['s1e01', 's1e02', 's1e03', 's1e04', 's1e05', 's1e06'],
    ],
  );

  static const all = [
    devInTheCity,
    riyaInChennai,
    meeraInKochi,
    souravInBhubaneswar,
    simranInHyderabad,
  ];

  /// The series told in [lang].
  static StorySeries forTelling(String lang) =>
      all.firstWhere((series) => series.tellings.contains(lang));

  /// The series in folder [id].
  static StorySeries byId(String id) =>
      all.firstWhere((series) => series.id == id);

  /// The season [episode] belongs to, counting from one: `s2e03` is in 2.
  static int seasonOf(String episode) =>
      int.tryParse(_season.firstMatch(episode)?.group(1) ?? '') ?? 1;

  static final _season = RegExp(r'^s(\d+)e');
}
