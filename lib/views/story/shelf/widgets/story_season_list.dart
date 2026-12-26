import 'package:flutter/material.dart';
import 'package:words625/courses/story.dart';
import 'package:words625/domain/story.dart';
import 'package:words625/views/story/shelf/story_shelf_search.dart';
import 'package:words625/views/story/shelf/widgets/story_episode_card.dart';
import 'package:words625/views/story/shelf/widgets/story_season_heading.dart';

/// Every season of [series] that has an episode matching [query], as
/// slivers: a heading, then that season's cards.
///
/// Seasons read in order, one before two. Newest-first put season two's
/// "episode 1" above season one's, and a reader could not tell where the
/// story starts.
///
/// Each season is a lazy list, so only the cards on screen are built, and a
/// keystroke in the search box rebuilds those and nothing else.
class StorySeasonList extends StatelessWidget {
  const StorySeasonList({
    super.key,
    required this.series,
    required this.episodes,
    required this.search,
    required this.query,
    required this.onOpen,
    this.progress = const {},
  });

  final StorySeries series;

  /// What the shelf knows of each episode, by id.
  final Map<String, StoryShelfEntry> episodes;
  final StoryShelfSearch search;

  /// Already folded by [StoryShelfSearch.fold].
  final String query;
  final ValueChanged<String> onOpen;

  /// How far the learner got in each episode they opened, by id.
  final Map<String, StoryProgress> progress;

  @override
  Widget build(BuildContext context) {
    final seasons = [
      for (final (n, ids) in series.seasons.indexed)
        (
          season: n + 1,
          total: ids.length,
          shown: [
            for (final (i, id) in ids.indexed)
              if (episodes[id] case final entry? when search.matches(id, query))
                (number: i + 1, entry: entry),
          ],
        ),
    ].where((season) => season.shown.isNotEmpty).toList();

    if (seasons.isEmpty) {
      return SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Text(
            query.isEmpty ? 'No episodes yet.' : 'No episode matches "$query".',
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    return SliverMainAxisGroup(
      slivers: [
        for (final season in seasons) ...[
          SliverToBoxAdapter(
            child: StorySeasonHeading(
              name: series.seasonName(season.season),
              episodes: season.total,
            ),
          ),
          SliverList.builder(
            itemCount: season.shown.length,
            itemBuilder: (context, i) {
              final (:number, :entry) = season.shown[i];
              return Padding(
                key: ValueKey(entry.id),
                padding: const EdgeInsets.only(bottom: 12),
                child: StoryEpisodeCard(
                  number: number,
                  story: entry,
                  progress: progress[entry.id],
                  onOpen: () => onOpen(entry.id),
                ),
              );
            },
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 8)),
        ],
      ],
    );
  }
}
