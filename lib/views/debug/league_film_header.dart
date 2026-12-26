// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import 'package:words625/core/extensions.dart';
import 'package:words625/views/leaderboard/components/league_shield.dart';
import 'package:words625/views/theme.dart';

/// The top of the league lab when it is being filmed: the league, and the
/// learner's XP and place, both counting to their new values as they change.
class LeagueFilmHeader extends StatelessWidget {
  const LeagueFilmHeader({
    required this.language,
    required this.rank,
    required this.xp,
    super.key,
  });

  final String language;
  final int rank;
  final int xp;

  static const Duration _roll = Duration(milliseconds: 700);

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 16, 12),
      decoration: ShapeDecoration(
        color: context.appSurface,
        shape: context.appCardShape(accent: context.appWarning),
      ),
      child: Row(
        children: [
          const LeagueShield('bronze', size: 52),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Bronze league',
                  style: text.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${language.toTitleCase} · top 10 move up',
                  style: text.bodySmall?.copyWith(
                    color: context.appTextSecondary,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisSize: MainAxisSize.min,
            children: [
              TweenAnimationBuilder<double>(
                tween: Tween(end: xp.toDouble()),
                duration: _roll,
                curve: Curves.easeOutCubic,
                builder: (context, value, _) => Text(
                  '${value.round()} XP',
                  style: text.titleMedium?.copyWith(
                    fontWeight: FontWeight.w900,
                    color: context.appWarning,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
              const SizedBox(height: 2),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 320),
                transitionBuilder: (child, animation) => FadeTransition(
                  opacity: animation,
                  child: SlideTransition(
                    position: Tween(
                      begin: const Offset(0, 0.6),
                      end: Offset.zero,
                    ).animate(animation),
                    child: child,
                  ),
                ),
                child: Text(
                  '#$rank',
                  key: ValueKey(rank),
                  style: text.labelLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: context.appTextSecondary,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
