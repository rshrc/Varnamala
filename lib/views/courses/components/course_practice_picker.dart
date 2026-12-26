import 'package:flutter/material.dart';
import 'package:auto_route/auto_route.dart';
import 'package:words625/core/responsive.dart';
import 'package:words625/application/lesson/course_exercise_factory.dart';
import 'package:words625/domain/course/course.dart';
import 'package:words625/views/theme.dart';

typedef CoursePracticeSelection = ({int unitIndex, int stageIndex});

Future<CoursePracticeSelection?> showCoursePracticePicker(
  BuildContext context,
  Course course,
) {
  final totalUnits = course.levels?.length ?? 0;
  final totalLessons = totalUnits * LessonStageKind.values.length;
  return showModalBottomSheet<CoursePracticeSelection>(
    context: context,
    constraints: kSheetConstraints,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => SafeArea(
      child: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.82,
        ),
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        decoration: BoxDecoration(
          color: context.appSurface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 42,
                height: 4,
                decoration: BoxDecoration(
                  color: context.appBorder,
                  borderRadius: BorderRadius.circular(
                    VarnamalaTheme.radiusRound,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Icon(
                  Icons.workspace_premium_rounded,
                  color: context.appWarning,
                  size: 30,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Practise ${course.courseName}',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      Text(
                        'Replay any of the $totalLessons lessons, as often as you like.',
                        style: TextStyle(color: context.appTextSecondary),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Flexible(
              child: GridView.builder(
                shrinkWrap: true,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: 1.12,
                ),
                itemCount: totalLessons,
                itemBuilder: (context, lessonIndex) {
                  final unitIndex =
                      lessonIndex ~/ LessonStageKind.values.length;
                  final stageIndex =
                      lessonIndex % LessonStageKind.values.length;
                  final stage = LessonStageKind.values[stageIndex];
                  final accent = context.appWarning;
                  return Card(
                    margin: EdgeInsets.zero,
                    clipBehavior: Clip.antiAlias,
                    color: context.appTint(accent),
                    shape: context.appCardShape(
                      accent: accent.withValues(alpha: .45),
                    ),
                    child: InkWell(
                      onTap: () => context.router.pop((
                        unitIndex: unitIndex,
                        stageIndex: stageIndex,
                      )),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(6, 8, 6, 11),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              '${lessonIndex + 1}',
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            const SizedBox(height: 3),
                            Text(
                              'U${unitIndex + 1} · ${stage.label}',
                              textAlign: TextAlign.center,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.labelSmall,
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
