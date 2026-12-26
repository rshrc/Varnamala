import 'package:flutter/material.dart';
import 'package:words625/core/enums.dart';
import 'package:words625/core/extensions.dart';
import 'package:words625/courses/story.dart';

/// The learner's language has no stories yet: say so, and offer the ones
/// that are told.
class StoryNotToldYet extends StatelessWidget {
  const StoryNotToldYet({
    super.key,
    required this.language,
    required this.chosen,
    required this.onChoose,
  });

  final TargetLanguage language;
  final String? chosen;
  final ValueChanged<String> onChoose;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 19),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Stories in ${language.name.toTitleCase} are on the way.',
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            Text(
              'Season one is told in Kannada and Hindi so far. Read one of those meanwhile:',
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: [
                for (final code in StoryLanguages.toldIn)
                  ChoiceChip(
                    label: Text(StoryLanguages.byCode[code]!.name.toTitleCase),
                    selected: chosen == code,
                    onSelected: (_) => onChoose(code),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
