import 'package:flutter/material.dart';
import 'package:words625/domain/story.dart';
import 'package:words625/views/theme.dart';
import 'package:words625/views/widgets/beta_badge.dart';

/// One episode on the Stories tab: its number, title, meaning and length,
/// and how much of it the learner has watched.
class StoryEpisodeCard extends StatelessWidget {
  const StoryEpisodeCard({
    super.key,
    required this.number,
    required this.story,
    required this.onOpen,
    this.progress,
  });

  final int number;
  final StoryShelfEntry story;
  final VoidCallback onOpen;

  /// How far the learner got; null if they have not opened it.
  final StoryProgress? progress;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final title = story.title;
    final accent = VarnamalaTheme.adaptiveAccent(
      context,
      context.appColors.courseColor(number - 1),
    );
    final lines = story.lines;
    final progress = this.progress;
    final watched = progress?.finished ?? false;
    final status = switch (progress) {
      null => '$lines lines · voiced',
      StoryProgress(finished: true) => 'Watched · $lines lines',
      _ => '${(progress.fraction * 100).round()}% watched · $lines lines',
    };
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onOpen,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 14, 12, 17),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: context.appTint(accent, .16),
                  borderRadius: BorderRadius.circular(AppRadius.medium),
                ),
                child: Text(
                  '$number',
                  style: text.headlineSmall?.copyWith(color: accent),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title == null
                          ? 'Episode $number'
                          : StorySpelling.casual.show(title.roman),
                      style: text.titleLarge,
                    ),
                    if (title?.gloss case final gloss?)
                      Text(gloss, style: text.bodyMedium),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            status,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: text.labelMedium,
                          ),
                        ),
                        if (story.isBeta) ...[
                          const SizedBox(width: 8),
                          const BetaBadge(compact: true),
                        ],
                      ],
                    ),
                    if (progress != null && !watched) ...[
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: progress.fraction,
                          minHeight: 5,
                          color: accent,
                          backgroundColor: context.appTint(accent, .16),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              watched
                  ? Icon(
                      Icons.check_circle_rounded,
                      color: context.appSuccess,
                      size: 38,
                      semanticLabel: 'Watched',
                    )
                  : Icon(Icons.play_circle_rounded, color: accent, size: 38),
            ],
          ),
        ),
      ),
    );
  }
}
