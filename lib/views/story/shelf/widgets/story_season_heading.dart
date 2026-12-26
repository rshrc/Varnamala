import 'package:flutter/material.dart';
import 'package:words625/views/widgets/section_title.dart';

/// A season's name above its episodes.
class StorySeasonHeading extends StatelessWidget {
  const StorySeasonHeading({
    super.key,
    required this.name,
    required this.episodes,
  });

  /// `Season two: The Lake`, from `StorySeries.seasonName`. Each series names
  /// its own seasons.
  final String name;
  final int episodes;

  @override
  Widget build(BuildContext context) => SectionTitle(
    name,
    subtitle: '$episodes episodes',
    padding: const EdgeInsets.fromLTRB(0, 16, 0, 12),
  );
}
