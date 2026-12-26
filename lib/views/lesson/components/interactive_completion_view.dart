import 'package:flutter/material.dart';
import 'package:auto_route/auto_route.dart';
import 'package:words625/routing/leave_page.dart';
import 'package:words625/views/app_motion.dart';
import 'package:words625/application/lesson/course_exercise_factory.dart';
import 'package:words625/application/lesson/interactive_course_progress.dart';
import 'package:words625/core/enums.dart';
import 'package:words625/core/responsive.dart';
import 'package:words625/domain/course/course.dart';
import 'package:words625/views/leaderboard/components/league_climb_panel.dart';
import 'package:words625/views/theme.dart';
import 'package:words625/views/widgets/maya.dart';
import 'package:words625/views/widgets/scene_hero.dart';
import 'package:words625/views/widgets/stat_art.dart';
import 'package:words625/views/widgets/stat_tile.dart';

class InteractiveCompletionView extends StatelessWidget {
  const InteractiveCompletionView({
    required this.course,
    required this.stage,
    required this.isReplay,
    required this.completion,
    this.language,
    this.xpEarned = 0,
    this.accuracy,
    super.key,
  });

  final Course course;
  final LessonStageKind stage;
  final bool isReplay;
  final InteractiveProgressAdvance? completion;

  /// The course's language, for the league panel.
  final TargetLanguage? language;

  /// What this stage was worth. The panel needs it to reconstruct where the
  /// learner stood before it landed.
  final int xpEarned;

  /// Share of answers that were right, from 0 to 100.
  final int? accuracy;

  static String rewardAction(
    LessonStageKind stage, {
    required bool courseComplete,
  }) {
    if (courseComplete) return 'league_up';
    return switch (stage) {
      LessonStageKind.discover => 'xp_spin',
      LessonStageKind.build => 'spin',
      LessonStageKind.recall => 'fly',
    };
  }

  @override
  Widget build(BuildContext context) {
    final courseComplete = completion?.courseCompleted ?? false;
    final title = isReplay
        ? 'Practice complete!'
        : courseComplete
        ? 'Course complete!'
        : '${stage.label} complete!';
    final subtitle = isReplay
        ? 'Replay this course whenever you want.'
        : courseComplete
        ? '${course.courseName} is now golden.'
        : stage == LessonStageKind.recall
        ? 'The next unit is ready.'
        : '${LessonStageKind.values[stage.index + 1].label} is ready.';

    final text = Theme.of(context).textTheme;
    final height = MediaQuery.sizeOf(context).height;
    final stats = [
      if (!isReplay && xpEarned > 0)
        StatTile.art(StatArt.xp, value: '+$xpEarned XP', label: 'Earned'),
      if (accuracy case final accuracy?)
        StatTile.art(
          StatArt.accuracy,
          value: '$accuracy%',
          label: accuracy == 100 ? 'Perfect!' : 'Accuracy',
        ),
    ];

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Scrollable, because on a short window - a phone in landscape, or
            // large text - the reward does not fit above the button.
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    SceneHero(
                      height: (height * .4).clamp(200.0, 360.0),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(0, 24, 0, 26),
                        child: FittedBox(
                          child: Maya(
                            isReplay
                                ? 'correct'
                                : rewardAction(
                                    stage,
                                    courseComplete: courseComplete,
                                  ),
                            size: 220,
                          ),
                        ),
                      ),
                    ),
                    ContentBounds(
                      gutter: false,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 14, 20, 12),
                        child: Column(
                          children: [
                            Text(
                              title,
                              textAlign: TextAlign.center,
                              style: text.headlineMedium,
                            ).arrive(context, delayMs: 60),
                            const SizedBox(height: 4),
                            Text(
                              subtitle,
                              textAlign: TextAlign.center,
                              style: text.titleMedium?.copyWith(
                                color: context.appTextSecondary,
                              ),
                            ),
                            if (stats.isNotEmpty) ...[
                              const SizedBox(height: 20),
                              StatRow(stats).emphasize(context, reward: true),
                            ],
                            // The climb is the reward. Showing the standings
                            // the moment the XP lands is the whole point of a
                            // league.
                            if (language case final language?
                                when !isReplay) ...[
                              const SizedBox(height: 26),
                              LeagueClimbPanel(
                                visiblePlaces: 3,
                                language: language,
                                xpJustEarned: xpEarned,
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // Bounded, or the button runs the full width of a desktop window.
            ContentBounds(
              gutter: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () => context.router.leave(),
                    child: const Text('Continue on path'),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
