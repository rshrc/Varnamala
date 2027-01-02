import 'package:flutter/material.dart';
import 'package:words625/application/match_provider.dart';
import 'package:words625/views/theme.dart';

/// The learner's words as Word Match knows them: mastered, still being
/// learned, and not met in a game yet, and what this run added.
///
/// Mastering takes four games, so a bar of mastered words alone would sit at
/// nothing for days. The learning share grows from the first game.
class MatchProgressCard extends StatelessWidget {
  const MatchProgressCard({required this.match, super.key});

  final MatchProvider match;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final total = match.learnedCount;
    final mastered = match.masteredCount;
    final learning = match.seenCount - mastered;
    final fresh = total - match.seenCount;
    final gains = [
      if (match.newlyMasteredCount > 0) '${match.newlyMasteredCount} mastered',
      if (match.strongerCount > 0) '${match.strongerCount} stronger',
    ];
    double share(int count) => total == 0 ? 0 : count / total;
    return Card(
      margin: EdgeInsets.zero,
      shape: context.appCardShape(),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.auto_stories_rounded, color: context.appSuccess),
                const SizedBox(width: 8),
                Expanded(child: Text('Your words', style: text.titleMedium)),
                if (gains.isNotEmpty)
                  Text(
                    '+${gains.join(', +')}',
                    style: text.titleSmall?.copyWith(color: context.appSuccess),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            Semantics(
              label:
                  '$mastered mastered, $learning learning, $fresh new, '
                  'of $total words',
              child: TweenAnimationBuilder<double>(
                tween: Tween(end: 1),
                duration: const Duration(milliseconds: 700),
                curve: Curves.easeOutCubic,
                builder: (context, grow, _) => ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.round),
                  child: SizedBox(
                    height: 10,
                    child: Stack(
                      children: [
                        Positioned.fill(
                          child: ColoredBox(color: context.appBorder),
                        ),
                        FractionallySizedBox(
                          alignment: AlignmentDirectional.centerStart,
                          heightFactor: 1,
                          widthFactor: share(mastered + learning) * grow,
                          child: ColoredBox(
                            color: context.appTint(context.appSuccess, .45),
                          ),
                        ),
                        FractionallySizedBox(
                          alignment: AlignmentDirectional.centerStart,
                          heightFactor: 1,
                          widthFactor: share(mastered) * grow,
                          child: ColoredBox(color: context.appSuccess),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '$mastered mastered · $learning learning · $fresh new',
              style: text.bodyMedium?.copyWith(color: context.appTextSecondary),
            ),
            if (mastered == 0)
              Text(
                'Match a word right in four games to master it.',
                style: text.bodySmall?.copyWith(
                  color: context.appTextSecondary,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
