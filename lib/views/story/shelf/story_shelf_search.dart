import 'package:words625/domain/story.dart';

/// Finds episodes on the Stories tab by what the reader types.
///
/// Matches the title as the card shows it (romanized, either spelling), in
/// its own script, its English meaning, and the episode number, so "lake",
/// "kere", "ಕೆರೆ" and "2" all find the same card. Case and spacing are
/// ignored; an empty query matches everything.
///
/// Each episode's searchable text is folded once, when the shelf loads, so a
/// keystroke only compares strings.
class StoryShelfSearch {
  StoryShelfSearch(Iterable<({StoryShelfEntry entry, int number})> episodes)
    : _text = {
        for (final (:entry, :number) in episodes)
          entry.id: (number: '$number', text: _searchText(entry, number)),
      };

  final Map<String, ({String number, String text})> _text;

  /// Whether episode [id] answers [query], already passed through [fold].
  bool matches(String id, String query) {
    if (query.isEmpty) return true;
    final episode = _text[id];
    if (episode == null) return false;
    return episode.number == query || episode.text.contains(query);
  }

  /// [query] as the episodes' text is stored: lower case, spaces collapsed.
  static String fold(String query) =>
      query.toLowerCase().trim().replaceAll(_spaces, ' ');

  static final _spaces = RegExp(r'\s+');

  /// Every field worth searching, folded and joined by a line break, which no
  /// folded query contains, so a match never straddles two fields.
  static String _searchText(StoryShelfEntry entry, int number) {
    final title = entry.title;
    if (title == null) return fold('Episode $number');
    return [
      title.roman,
      StorySpelling.casual.show(title.roman),
      title.native,
      title.gloss ?? '',
    ].map(fold).join('\n');
  }
}
