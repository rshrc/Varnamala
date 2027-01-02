import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:words625/application/match_provider.dart';
import 'package:words625/views/app_motion.dart';
import 'package:words625/views/theme.dart';
import 'package:words625/views/widgets/maya.dart';

/// Maya on her island (or moon), reacting to how the run is going.
class MatchCoach extends StatelessWidget {
  const MatchCoach({required this.match, super.key});

  static const double height = 116;

  final MatchProvider match;

  @override
  Widget build(BuildContext context) {
    final words = match.mode == MatchMode.words;
    // A miss is the moment to learn the word, so say what the tapped one
    // actually means rather than only that it was wrong.
    // It stays up until the next match, long enough to read.
    final tapped = match.lastMistake;
    final (action, line, accent) = tapped != null
        ? (
            'glasses',
            '${tapped.script ?? tapped.shown} is “${tapped.meaning}”.',
            match.missedPair != null ? context.appDanger : context.appInfo,
          )
        : match.missedPair != null
        ? (
            'glasses',
            'Not that one. ${MatchProvider.missPenaltySeconds} seconds lost.',
            context.appDanger,
          )
        : match.isRunningLow
        ? ('super_call', 'Hurry, time is nearly up!', context.appDanger)
        : match.multiplier > 1
        ? (
            'fire',
            '${match.combo} in a row! Points ×${match.multiplier}',
            context.appWarning,
          )
        : match.totalMatches > 0
        ? (
            'biceps',
            words && match.bonusSecondsLeft > 0
                ? 'Five in a row puts ${MatchProvider.streakBonusSeconds} seconds back.'
                : 'Three in a row doubles your points.',
            null,
          )
        : (
            'match_madness',
            words
                ? 'Tap a word, then its meaning.'
                : 'Tap a sound, then its letter.',
            null,
          );
    final orbit = context.appColors.scene == AppScene.orbit;
    return SizedBox(
      height: height,
      child: Row(
        children: [
          SizedBox(
            width: 116,
            height: height,
            child: Stack(
              alignment: Alignment.bottomCenter,
              children: [
                SvgPicture.asset(
                  orbit
                      ? 'assets/images/scene_moon.svg'
                      : 'assets/images/scene_lagoon.svg',
                  width: 116,
                  excludeFromSemantics: true,
                ),
                Positioned(bottom: 26, child: Maya(action, size: 88)),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Semantics(
              liveRegion: true,
              child: Card(
                margin: EdgeInsets.zero,
                color: accent == null ? null : context.appTint(accent),
                shape: context.appCardShape(accent: accent),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(14, 12, 14, 15),
                  child: Text(
                    line,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
              ).emphasize(context, key: ValueKey(line)),
            ),
          ),
        ],
      ),
    );
  }
}
