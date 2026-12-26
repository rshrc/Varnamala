import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:words625/application/match_provider.dart';
import 'package:words625/core/responsive.dart';
import 'package:words625/views/match/components/match_coach.dart';
import 'package:words625/views/match/components/match_header.dart';
import 'package:words625/views/match/components/match_tile.dart';
import 'package:words625/views/theme.dart';

/// The game in play: the clock, two columns of tiles, and Maya underneath.
class MatchBoard extends StatelessWidget {
  const MatchBoard({required this.match, super.key});

  final MatchProvider match;

  static const _gap = 10.0;

  MatchTileState _prompt(String label) => match.matchedPrompts.contains(label)
      ? MatchTileState.matched
      : match.missedPair?.prompt == label
      ? MatchTileState.missed
      : match.selectedPrompt == label
      ? MatchTileState.selected
      : MatchTileState.idle;

  MatchTileState _answer(String label) => match.matchedAnswers.contains(label)
      ? MatchTileState.matched
      : match.missedPair?.answer == label
      ? MatchTileState.missed
      : match.selectedAnswer == label
      ? MatchTileState.selected
      : MatchTileState.idle;

  @override
  Widget build(BuildContext context) {
    // Two columns of tiles read as pairs only while they are close enough to
    // scan together; full window width pulls them apart.
    return ContentBounds(
      maxWidth: ContentWidth.column,
      gutter: false,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          children: [
            MatchHeader(match: match),
            const SizedBox(height: 14),
            Expanded(
              child: LayoutBuilder(
                builder: (context, space) {
                  final rows = max(match.prompts.length, match.answers.length);
                  if (rows == 0) return const SizedBox.shrink();
                  // Maya only takes the space the tiles can spare.
                  final spare =
                      space.maxHeight - MatchProvider.boardSize * (60 + _gap);
                  final coach = spare >= MatchCoach.height;
                  final room =
                      space.maxHeight - (coach ? MatchCoach.height : 0);
                  final height = min(76.0, room / rows - _gap);
                  return Stack(
                    alignment: Alignment.center,
                    children: [
                      Column(
                        children: [
                          for (var row = 0; row < rows; row++)
                            Padding(
                              padding: const EdgeInsets.only(bottom: _gap),
                              child: SizedBox(
                                height: height,
                                child: Row(
                                  children: [
                                    _Slot(
                                      label: match.prompts.elementAtOrNull(row),
                                      state: _prompt,
                                      learning: false,
                                      onTap: match.selectPrompt,
                                    ),
                                    const SizedBox(width: 12),
                                    _Slot(
                                      label: match.answers.elementAtOrNull(row),
                                      state: _answer,
                                      learning: true,
                                      onTap: match.selectAnswer,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          if (coach) ...[
                            const Spacer(),
                            MatchCoach(match: match),
                          ],
                        ],
                      ),
                      if (match.roundPulse > 0)
                        IgnorePointer(
                          child: _RoundBanner(
                            key: ValueKey(match.roundPulse),
                            round: match.round,
                          ),
                        ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A fixed place on the board. When its pair is cleared the old tile shrinks
/// away and the replacement grows in, while every other tile holds still.
class _Slot extends StatelessWidget {
  const _Slot({
    required this.label,
    required this.state,
    required this.learning,
    required this.onTap,
  });

  final String? label;
  final MatchTileState Function(String) state;
  final bool learning;
  final ValueChanged<String> onTap;

  @override
  Widget build(BuildContext context) {
    final label = this.label;
    return Expanded(
      child: AnimatedSwitcher(
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 300),
        switchInCurve: Curves.easeOutBack,
        switchOutCurve: Curves.easeInCubic,
        transitionBuilder: (child, animation) => ScaleTransition(
          scale: Tween<double>(begin: .72, end: 1).animate(animation),
          child: FadeTransition(
            opacity: animation.drive(
              TweenSequence([
                TweenSequenceItem(tween: Tween(begin: 0, end: 1), weight: 1),
                TweenSequenceItem(tween: ConstantTween(1), weight: 1),
              ]),
            ),
            child: child,
          ),
        ),
        child: label == null
            ? const SizedBox.expand()
            : MatchTile(
                key: ValueKey(label),
                label: label,
                state: state(label),
                learning: learning,
                onTap: () => onTap(label),
              ),
      ),
    );
  }
}

class _RoundBanner extends StatelessWidget {
  const _RoundBanner({required this.round, super.key});

  final int round;

  @override
  Widget build(BuildContext context) {
    final fill = context.appFill(context.appSuccess);
    final ink = context.appOn(fill);
    final text = Theme.of(context).textTheme;
    final banner = Material(
      color: fill,
      shape: RaisedBorder(
        edge: edgeColorFor(fill),
        radius: AppRadius.xLarge,
        depth: 5,
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(28, 16, 28, 22),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Round $round cleared!',
              style: text.headlineSmall?.copyWith(color: ink),
            ),
            Text(
              'More time on the clock',
              style: text.bodyLarge?.copyWith(color: ink),
            ),
          ],
        ),
      ),
    );
    if (MediaQuery.disableAnimationsOf(context)) {
      return banner.animate().fadeOut(delay: 900.ms, duration: 1.ms);
    }
    return banner
        .animate()
        .scaleXY(begin: .7, duration: 260.ms, curve: Curves.easeOutBack)
        .then(delay: 640.ms)
        .fadeOut(duration: 280.ms)
        .moveY(end: -20, duration: 280.ms);
  }
}
