/// One Katha series: its own city and its own newcomer, told in the
/// languages of that city.
class KathaSeries {
  const KathaSeries({
    required this.id,
    required this.title,
    required this.hero,
    required this.city,
    required this.tellings,
    required this.seasons,
  });

  /// The folder, under `stories/` and `assets/katha/`.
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

  /// The shelf's line under the heading, naming the language being learnt.
  String blurb(String language) =>
      'Watch, listen, and follow $hero through $city while picking up '
      '$language in context.';
}
