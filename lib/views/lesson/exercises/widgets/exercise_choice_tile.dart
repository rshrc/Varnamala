import 'package:flutter/material.dart';
import 'package:words625/views/app_motion.dart';
import 'package:words625/views/lesson/exercises/exercise_evaluation.dart';
import 'package:words625/views/theme.dart';

class ExerciseChoiceTile extends StatelessWidget {
  const ExerciseChoiceTile({
    required this.text,
    required this.selected,
    required this.onTap,
    this.mark = AnswerMark.none,
    this.number,
    this.script,
    this.listen,
    this.compact = false,
    super.key,
  });

  final String text;
  final int? number;
  final String? script;
  final VoidCallback? listen;
  final bool compact;

  final bool selected;
  final VoidCallback onTap;

  /// Set once the answer has been checked, so the tile itself carries the
  /// verdict instead of leaving it all to the band at the bottom of the screen.
  final AnswerMark mark;

  @override
  Widget build(BuildContext context) {
    final marked = mark.color(context);
    if (context.appColors.illustrated) {
      final theme = Theme.of(context);
      final colors = theme.colorScheme;
      final accent = marked ?? (selected ? colors.primary : null);
      final indicator =
          mark.icon ?? (selected ? Icons.check_circle_rounded : null);
      final numberLabel = indicator != null
          ? SizedBox.square(
              dimension: number == null ? 23 : 26,
              child: Center(
                child: Icon(
                  indicator,
                  color: accent,
                  size: 23,
                ).emphasize(context, key: ValueKey(mark)),
              ),
            )
          : number != null
          ? Container(
              alignment: Alignment.center,
              constraints: const BoxConstraints(minWidth: 26, minHeight: 26),
              decoration: BoxDecoration(
                border: Border.all(color: colors.outlineVariant),
                color: theme.scaffoldBackgroundColor,
                borderRadius: BorderRadius.circular(
                  compact ? AppRadius.round : AppRadius.small,
                ),
              ),
              child: Text('$number', style: theme.textTheme.labelMedium),
            )
          : Icon(
              Icons.radio_button_unchecked_rounded,
              size: 20,
              color: colors.outline,
            );
      final audio = listen == null
          ? null
          : IconButton(
              tooltip: 'Listen to $text',
              onPressed: listen,
              icon: const Icon(Icons.volume_up_outlined, size: 20),
            );
      final label = Text(
        text,
        style:
            (compact ? theme.textTheme.titleLarge : theme.textTheme.titleMedium)
                ?.copyWith(
                  fontWeight: FontWeight.w700,
                  fontSize: compact ? 21 : 17,
                ),
      );
      final native = script == null
          ? null
          : Text(script!, style: theme.textTheme.bodyMedium);
      return Card(
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        color: accent == null ? null : context.appTint(accent, .15),
        shape: context.appCardShape(accent: accent),
        child: Semantics(
          selected: selected,
          button: true,
          value: mark.semanticLabel,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                14,
                compact ? 4 : 6,
                audio == null ? 14 : 4,
                compact ? 17 : 9,
              ),
              child: compact
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [numberLabel, ?audio],
                        ),
                        const SizedBox(height: 5),
                        label,
                        ?native,
                      ],
                    )
                  : ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 48),
                      child: Row(
                        children: [
                          numberLabel,
                          const SizedBox(width: 12),
                          Expanded(
                            child: Wrap(
                              spacing: 8,
                              alignment: WrapAlignment.spaceBetween,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [label, ?native],
                            ),
                          ),
                          ?audio,
                        ],
                      ),
                    ),
            ),
          ),
        ),
      );
    }

    final accent = marked ?? (selected ? context.appInfo : null);
    final radius = BorderRadius.circular(VarnamalaTheme.radiusMedium);

    return Semantics(
      button: true,
      selected: selected,
      label: mark.semanticLabel == null ? null : '$text. ${mark.semanticLabel}',
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        curve: Curves.easeOut,
        decoration: BoxDecoration(
          color: accent == null
              ? context.appSurface
              // A marked tile carries more fill than a merely selected one:
              // the verdict has to be readable from across the room.
              : accent.withValues(alpha: mark.isMarked ? 0.20 : 0.12),
          borderRadius: radius,
          border: Border.all(
            color: accent ?? context.appBorder,
            width: accent == null ? 1.5 : 2,
          ),
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: radius,
          child: InkWell(
            onTap: onTap,
            borderRadius: radius,
            child: Container(
              width: double.infinity,
              constraints: const BoxConstraints(minHeight: 54),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      text,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: accent ?? context.appTextPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  if (mark.icon case final icon?) ...[
                    const SizedBox(width: 10),
                    Icon(icon, color: marked, size: 22),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
