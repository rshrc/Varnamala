import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:words625/routing/leave_page.dart';
import 'package:words625/application/match_provider.dart';
import 'package:words625/views/theme.dart';
import 'package:words625/views/widgets/stat_art.dart';

/// The clock, the way through this round, and the score.
class MatchHeader extends StatelessWidget {
  const MatchHeader({required this.match, super.key});

  final MatchProvider match;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final low = match.isRunningLow;
    final clock = low ? context.appDanger : context.appAccent;
    return Column(
      children: [
        const SizedBox(height: 8),
        Row(
          children: [
            IconButton(
              tooltip: 'Close',
              padding: EdgeInsets.zero,
              alignment: Alignment.centerLeft,
              icon: const Icon(Icons.close_rounded),
              color: context.appTextSecondary,
              onPressed: () => context.router.leave(),
            ),
            Expanded(
              child: TweenAnimationBuilder<double>(
                tween: Tween(
                  end: (match.secondsRemaining / MatchProvider.startingSeconds)
                      .clamp(0.0, 1.0),
                ),
                duration: const Duration(milliseconds: 400),
                builder: (context, value, _) => LinearProgressIndicator(
                  value: value,
                  minHeight: 14,
                  color: clock,
                  semanticsLabel: 'Time left',
                ),
              ),
            ),
            const SizedBox(width: 12),
            Icon(Icons.timer_rounded, size: 20, color: clock),
            const SizedBox(width: 4),
            // Wide enough for three digits, so the bar never changes length.
            SizedBox(
              width: 32,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Text(
                    '${match.secondsRemaining}',
                    style: text.titleMedium?.copyWith(
                      color: clock,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  // Five in a row bought time back: say so where the time is.
                  if (match.timePulse > 0)
                    Positioned(
                      left: 0,
                      top: 18,
                      child: IgnorePointer(
                        child:
                            Text(
                                  '+${match.lastBonusSeconds}s',
                                  key: ValueKey(match.timePulse),
                                  style: text.titleSmall?.copyWith(
                                    color: context.appSuccess,
                                  ),
                                )
                                .animate()
                                .moveY(end: 10, duration: 700.ms)
                                .fadeOut(delay: 300.ms, duration: 400.ms),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            Text('Round ${match.round + 1}', style: text.titleMedium),
            const SizedBox(width: 12),
            Expanded(child: _RoundPips(done: match.matchesThisRound)),
            const SizedBox(width: 16),
            _Score(match: match),
          ],
        ),
      ],
    );
  }
}

/// One mark for each pair this round needs.
class _RoundPips extends StatelessWidget {
  const _RoundPips({required this.done});

  final int done;

  @override
  Widget build(BuildContext context) => Semantics(
    label: '$done of ${MatchProvider.matchesPerRound} pairs',
    child: Row(
      spacing: 4,
      children: [
        for (var i = 0; i < MatchProvider.matchesPerRound; i++)
          Expanded(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              height: 8,
              decoration: BoxDecoration(
                color: i < done ? context.appSuccess : context.appBorder,
                borderRadius: BorderRadius.circular(AppRadius.round),
              ),
            ),
          ),
      ],
    ),
  );
}

class _Score extends StatelessWidget {
  const _Score({required this.match});

  final MatchProvider match;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.centerRight,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            StatArt.xp.icon(size: 26),
            const SizedBox(width: 2),
            Text('${match.score}', style: text.titleLarge),
          ],
        ),
        if (match.matchPulse > 0)
          Positioned(
            right: 0,
            top: -6,
            child: IgnorePointer(
              child: Text(
                '+${match.lastMatchPoints}',
                key: ValueKey(match.matchPulse),
                style: text.titleMedium?.copyWith(color: context.appWarning),
              ).animate().moveY(end: -26, duration: 620.ms).fadeOut(),
            ),
          ),
      ],
    );
  }
}
