import 'package:flutter/material.dart';
import 'package:words625/courses/story.dart';

/// What is playing, in the app bar: the episode's name, with
/// `Season 2 · Episode 3` under it.
class StoryEpisodeCaption extends StatelessWidget {
  const StoryEpisodeCaption({
    super.key,
    required this.title,
    required this.series,
    required this.episode,
  });

  final String title;
  final StorySeries series;

  /// The episode id: `s2e03`.
  final String episode;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final place = series.placeOf(episode);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: text.titleLarge?.copyWith(height: 1.15),
        ),
        if (place != null)
          Text(
            'Season ${place.season} · Episode ${place.episode}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: text.labelMedium,
          ),
      ],
    );
  }
}
