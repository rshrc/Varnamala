import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:words625/views/app_motion.dart';
import 'package:words625/views/courses/components/course_badge.dart';
import 'package:words625/views/theme.dart';

/// One path stop. The node owns navigation, progress and unlock rules.
class CourseStop extends StatelessWidget {
  const CourseStop({
    required this.title,
    required this.courseId,
    required this.index,
    required this.current,
    required this.locked,
    required this.complete,
    required this.done,
    required this.total,
    required this.onOpen,
    required this.onDiscuss,
    required this.onHint,
    super.key,
  });

  final String title;
  final String? courseId;
  final int index, done, total;
  final bool current, locked, complete;
  final VoidCallback onOpen, onDiscuss;
  final VoidCallback? onHint;

  static const _worlds = ['saturn', 'tide', 'moon', 'ember', 'ice', 'star'];

  static const _landmarks = {
    'words': 'scene_shop',
    'basics': 'scene_auto',
    'greetings': 'scene_home',
    'introductions': 'vocab/hello',
    'family': 'vocab/family',
    'food': 'vocab/food',
    'numbers': 'vocab/clock',
    'colours': 'vocab/flower',
    'travel': 'vocab/car',
    'time': 'vocab/sun',
    'shopping': 'vocab/money',
    'health': 'vocab/doctor',
    'home': 'vocab/house',
    'work': 'vocab/teacher',
    'emotions': 'vocab/heart',
    'festivals': 'vocab/lamp',
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final landmark = _landmarks[courseId] ?? 'vocab/book';
    final orbit = context.appColors.scene == AppScene.orbit;
    final label = complete
        ? 'Practice'
        : locked
        ? 'Locked'
        : done > 0
        ? 'Continue'
        : 'Start';
    final picture = InkWell(
      borderRadius: BorderRadius.circular(AppRadius.large),
      onTap: onOpen,
      onLongPress: onDiscuss,
      excludeFromSemantics: true,
      child: Opacity(
        opacity: locked ? .68 : 1,
        child: AspectRatio(
          aspectRatio: 176 / 132,
          child: orbit
              ? SvgPicture.asset(
                  'assets/images/scene_${_worlds[index % _worlds.length]}.svg',
                  excludeFromSemantics: true,
                )
              : Stack(
                  fit: StackFit.expand,
                  children: [
                    SvgPicture.asset(
                      'assets/images/scene_lagoon.svg',
                      excludeFromSemantics: true,
                    ),
                    Align(
                      alignment: const Alignment(-.28, -.24),
                      child: FractionallySizedBox(
                        widthFactor: .54,
                        heightFactor: .56,
                        child: SvgPicture.asset(
                          'assets/images/$landmark.svg',
                          excludeFromSemantics: true,
                        ),
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
    // The signs sit in the empty corners of the scenery.
    final art = Stack(
      clipBehavior: Clip.none,
      children: [
        Padding(padding: const EdgeInsets.only(top: 12), child: picture),
        Positioned(
          left: -4,
          top: -2,
          child: CourseBadge.discussion(onTap: onDiscuss),
        ),
        if (onHint != null)
          Positioned(
            right: -6,
            bottom: -12,
            child: CourseBadge.tip(onTap: onHint),
          ),
      ],
    );
    final card = Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      shape: current
          ? context.appCardShape(accent: colors.primary, depth: 4)
          : null,
      child: InkWell(
        onTap: onOpen,
        onLongPress: onDiscuss,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 14, 8, 17),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                complete
                    ? '$total lessons · practise anytime'
                    : current
                    ? 'Lesson ${done + 1} of $total'
                    : '$total lessons',
                textAlign: TextAlign.center,
                style: theme.textTheme.labelMedium,
              ),
              const SizedBox(height: 4),
              Text(
                title,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleLarge,
              ),
              const SizedBox(height: 10),
              if (current)
                FilledButton.icon(
                  onPressed: onOpen,
                  style: compactButton,
                  icon: const Icon(Icons.arrow_forward_rounded, size: 17),
                  iconAlignment: IconAlignment.end,
                  label: Text(label),
                )
              else
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      complete
                          ? Icons.workspace_premium_rounded
                          : locked
                          ? Icons.lock_outline
                          : Icons.play_arrow_rounded,
                      size: 17,
                      color: complete ? context.appWarning : null,
                    ),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(label, style: theme.textTheme.labelLarge),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
    final landmarkArt = Semantics(
      button: true,
      label: complete
          ? '$title, course complete. Tap to practise any lesson.'
          : title,
      onTap: onOpen,
      child: current ? art.arrive(context) : art,
    );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: LayoutBuilder(
        builder: (context, space) {
          if (space.maxWidth < 280 ||
              MediaQuery.textScalerOf(context).scale(16) > 21) {
            return Column(
              children: [
                SizedBox(width: 156, child: landmarkArt),
                card,
              ],
            );
          }
          final items = [
            Expanded(child: landmarkArt),
            const SizedBox(width: 8),
            Expanded(child: card),
          ];
          return Row(children: index.isEven ? items : items.reversed.toList());
        },
      ),
    );
  }
}
