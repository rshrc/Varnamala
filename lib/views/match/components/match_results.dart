import 'package:flutter/material.dart';
import 'package:words625/application/match_provider.dart';
import 'package:words625/core/responsive.dart';
import 'package:words625/views/match/components/match_practise_list.dart';
import 'package:words625/views/match/components/match_progress_card.dart';
import 'package:words625/views/app_motion.dart';
import 'package:words625/views/theme.dart';
import 'package:words625/views/widgets/maya.dart';
import 'package:words625/views/widgets/scene_hero.dart';
import 'package:words625/views/widgets/stat_art.dart';
import 'package:words625/views/widgets/stat_tile.dart';

/// Time is up: what the run was worth, and another go.
class MatchResults extends StatelessWidget {
  const MatchResults({
    required this.match,
    required this.onPlayAgain,
    required this.onExit,
    super.key,
  });

  final MatchProvider match;
  final VoidCallback onPlayAgain;
  final VoidCallback onExit;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scored = match.score > 0;
    final words = match.mode == MatchMode.words;
    final height = MediaQuery.sizeOf(context).height;
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              children: [
                SceneHero(
                  height: words
                      ? (height * .3).clamp(170.0, 300.0)
                      : (height * .42).clamp(200.0, 360.0),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(0, 28, 0, 26),
                    child: FittedBox(
                      child: Maya(scored ? 'xp_spin' : 'weights', size: 220),
                    ),
                  ),
                ),
                ContentBounds(
                  gutter: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 14, 20, 12),
                    child: Column(
                      children: [
                        Text(
                          match.isNewBest ? 'New best!' : "Time's up!",
                          style: text.headlineMedium?.copyWith(
                            color: match.isNewBest ? context.appWarning : null,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          scored
                              ? 'You earned ${match.score} XP'
                              : 'Match a pair to start scoring.',
                          textAlign: TextAlign.center,
                          style: text.titleMedium?.copyWith(
                            color: context.appTextSecondary,
                          ),
                        ),
                        // What was learned comes before what was scored.
                        if (words) ...[
                          if (match.toPractise.isNotEmpty) ...[
                            const SizedBox(height: 20),
                            MatchPractiseList(match: match),
                          ],
                          const SizedBox(height: 16),
                          MatchProgressCard(match: match),
                        ],
                        const SizedBox(height: 20),
                        StatRow([
                          StatTile.art(
                            StatArt.xp,
                            value: '${match.score}',
                            label: 'Score',
                          ),
                          StatTile.art(
                            StatArt.streak,
                            value: '${match.bestCombo}',
                            label: 'Best streak',
                          ),
                        ]),
                        const SizedBox(height: 10),
                        StatRow([
                          StatTile.art(
                            StatArt.accuracy,
                            value: '${match.totalMatches}',
                            label: 'Pairs matched',
                          ),
                          StatTile(
                            icon: const Icon(Icons.flag_rounded),
                            accent: context.appInfo,
                            value: '${match.round}',
                            label: 'Rounds cleared',
                          ),
                        ]),
                      ],
                    ).arrive(context),
                  ),
                ),
              ],
            ),
          ),
        ),
        ContentBounds(
          gutter: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                FilledButton(
                  onPressed: onPlayAgain,
                  child: const Text('Play again'),
                ),
                const SizedBox(height: 4),
                TextButton(onPressed: onExit, child: const Text('Done')),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
