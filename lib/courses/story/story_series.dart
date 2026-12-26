/// One story series: its own city and its own newcomer, told in the
/// languages of that city.
class StorySeries {
  const StorySeries({
    required this.id,
    required this.title,
    required this.hero,
    required this.city,
    required this.tellings,
    required this.seasons,
    this.seasonTitles = const [],
  });

  /// The folder, under `stories/` and `assets/stories/`.
  final String id;

  /// The shelf's heading: `Dev in the City`.
  final String title;

  /// Who the reader follows, and where: `Dev`, `the city`.
  final String hero;
  final String city;

  /// The telling codes it is told in: `kn`, `hi`.
  final List<String> tellings;

  /// Each season's episodes, in order. A season with no episodes yet is left
  /// off the shelf.
  final List<List<String>> seasons;

  /// Every episode of every season: the last episode of one season leads
  /// into the first of the next.
  List<String> get episodes => [for (final season in seasons) ...season];

  /// Each season's own name, by position: `The Lake` for season two. A season
  /// with no entry, or a null one, is just numbered.
  final List<String?> seasonTitles;

  /// Where [episode] falls: its season, and its number within that season,
  /// both counting from one. Null for an episode this series doesn't have.
  ({int season, int episode})? placeOf(String episode) {
    for (final (s, ids) in seasons.indexed) {
      final at = ids.indexOf(episode);
      if (at >= 0) return (season: s + 1, episode: at + 1);
    }
    return null;
  }

  /// The shelf's heading for [season], counting from one:
  /// `Season one`, `Season two: The Lake`.
  String seasonName(int season) {
    final title = season <= seasonTitles.length
        ? seasonTitles[season - 1]
        : null;
    final number = season <= _numbers.length ? _numbers[season - 1] : '$season';
    return title == null ? 'Season $number' : 'Season $number: $title';
  }

  static const _numbers = ['one', 'two', 'three', 'four', 'five', 'six'];

  /// The shelf's line under the heading, naming the language being learnt.
  String blurb(String language) =>
      'Watch, listen, and follow $hero through $city while picking up '
      '$language in context.';
}
