import 'package:flutter/material.dart';
import 'package:words625/courses/story.dart';
import 'package:words625/domain/story.dart';
import 'package:words625/views/theme.dart';
import 'package:words625/views/widgets/section_title.dart';

/// "Continue watching" at the top of the Stories tab: the episode the
/// learner was in, by name, season and number, how far they got, and one
/// button that picks up at that line. After an episode ends it becomes
/// "Up next" and offers the following one.
class StoryContinueCard extends StatelessWidget {
  const StoryContinueCard({
    super.key,
    required this.series,
    required this.entry,
    required this.resume,
    required this.onOpen,
  });

  final StorySeries series;

  /// The episode's title and length, from the shelf index.
  final StoryShelfEntry entry;
  final StoryResume resume;

  /// Opens [StoryShelfEntry.id] at a line, counting from 0.
  final void Function(String episode, int line) onOpen;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final season = StoryCatalogue.seasonOf(entry.id);
    final number = series.seasons[season - 1].indexOf(entry.id) + 1;
    final progress = resume.progress;
    final started = progress != null && !progress.finished;
    final line = started ? progress.line : 0;
    final accent = VarnamalaTheme.adaptiveAccent(
      context,
      context.appColors.courseColor(number - 1),
    );
    final title = entry.title;
    void open() => onOpen(entry.id, line);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionTitle(
          resume.upNext ? 'Up next' : 'Continue watching',
          padding: const EdgeInsets.fromLTRB(0, 4, 0, 10),
        ),
        Card(
          margin: EdgeInsets.zero,
          clipBehavior: Clip.antiAlias,
          color: context.appTint(accent, .10),
          child: InkWell(
            onTap: open,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 60,
                        height: 60,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: context.appTint(accent, .22),
                          borderRadius: BorderRadius.circular(AppRadius.medium),
                        ),
                        child: Text(
                          '$number',
                          style: text.headlineMedium?.copyWith(color: accent),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${series.seasonName(season)} · Episode $number',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: text.labelMedium,
                            ),
                            Text(
                              title == null
                                  ? 'Episode $number'
                                  : StorySpelling.casual.show(title.roman),
                              style: text.titleLarge,
                            ),
                            if (title?.gloss case final gloss?)
                              Text(gloss, style: text.bodyMedium),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  if (started) ...[
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: progress.fraction,
                        minHeight: 6,
                        color: accent,
                        backgroundColor: context.appTint(accent, .20),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Line ${progress.line + 1} of ${progress.lines}',
                      style: text.labelMedium,
                    ),
                    const SizedBox(height: 12),
                  ],
                  FilledButton.icon(
                    onPressed: open,
                    icon: const Icon(Icons.play_arrow_rounded),
                    label: Text(started ? 'Continue' : 'Start episode $number'),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}
