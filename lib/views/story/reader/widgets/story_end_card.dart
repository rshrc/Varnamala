import 'package:flutter/material.dart';
import 'package:words625/views/app_motion.dart';
import 'package:words625/views/theme.dart';
import 'package:words625/views/widgets/maya.dart';

/// Shown once the last line has played.
class StoryEndCard extends StatelessWidget {
  const StoryEndCard({super.key, required this.hasNext});

  /// Whether another episode follows this one.
  final bool hasNext;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final accent = context.appSuccess;
    return Card(
      margin: const EdgeInsets.only(top: 8),
      color: context.appTint(accent),
      shape: context.appCardShape(accent: accent.withValues(alpha: .45)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 13),
        child: Row(
          children: [
            const Maya('correct', size: 58),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Episode finished!', style: text.titleLarge),
                  Text(
                    hasNext
                        ? 'Ready for the next one?'
                        : 'The end, for now. More is being written.',
                    style: text.bodyMedium,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ).arrive(context);
  }
}
