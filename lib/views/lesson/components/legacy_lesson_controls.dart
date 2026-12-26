import 'dart:math';

import 'package:flutter/material.dart';
import 'package:auto_route/auto_route.dart';
import 'package:provider/provider.dart';
import 'package:words625/application/level_provider.dart';
import 'package:words625/views/theme.dart';
import 'package:words625/views/widgets/maya.dart';

class CheckButton extends StatelessWidget {
  const CheckButton({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
      child: Consumer<LessonProvider>(
        builder: (context, lessonState, child) {
          String title;
          Color backgroundColor;

          if (lessonState.answerState == AnswerState.correct ||
              lessonState.answerState == AnswerState.readyForNext) {
            title = "Continue";
            backgroundColor = context.appSuccess;
          } else if (lessonState.answerState == AnswerState.incorrect) {
            title = "Got it";
            backgroundColor = context.appDanger;
          } else {
            title = "Check answer";
            backgroundColor = context.appAccent;
          }

          final isEnabled = lessonState.selectedAnswer != null;

          return SizedBox(
            width: double.infinity,
            child: FilledButton(
              style: context.appButton(backgroundColor),
              onPressed: isEnabled
                  ? () {
                      if (lessonState.answerState != AnswerState.readyForNext) {
                        final checkAnswer = lessonState.checkAnswer();
                        if (checkAnswer) {
                          if (lessonState.answerState == AnswerState.correct) {
                            lessonState.changeAnswerState(
                              AnswerState.readyForNext,
                            );
                          }
                        }
                      } else if (lessonState.answerState ==
                          AnswerState.readyForNext) {
                        lessonState.next(context);
                      }
                    }
                  : null,
              child: Text(title),
            ),
          );
        },
      ),
    );
  }
}

class LevelPlayerChoice extends StatelessWidget {
  const LevelPlayerChoice({super.key});

  @override
  Widget build(BuildContext context) {
    final styles = [
      _CelebrationStyle(
        action: 'xp_spin',
        title: 'Level Complete!',
        subtitle: 'Brilliant focus. You cleared this level.',
      ),
      _CelebrationStyle(
        action: 'fly',
        title: 'That Was Fast!',
        subtitle: 'You are climbing fast. Keep the streak alive.',
      ),
      _CelebrationStyle(
        action: 'spin',
        title: 'Excellent Work!',
        subtitle: 'Every lesson gets you closer to mastery.',
      ),
    ];
    final style = styles[Random().nextInt(styles.length)];

    return Dialog(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Maya(style.action, size: 128),
            const SizedBox(height: 20),
            Text(
              style.title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(style.subtitle, style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 28),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () => context.router.maybePop(),
                child: const Text('Continue'),
              ),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () async {
                await context.router.maybePop();
                await context.router.maybePop();
              },
              child: const Text('Back to path'),
            ),
          ],
        ),
      ),
    );
  }
}

class CourseCompletionPlayerChoice extends StatelessWidget {
  const CourseCompletionPlayerChoice({super.key});

  @override
  Widget build(BuildContext context) {
    final styles = [
      _CelebrationStyle(
        action: 'league_up',
        title: 'Course Complete!',
        subtitle: "You've mastered all the lessons.",
      ),
      _CelebrationStyle(
        action: 'xp_spin',
        title: 'Legendary Finish!',
        subtitle: 'That was a strong finish. Keep practicing.',
      ),
      _CelebrationStyle(
        action: 'fly',
        title: 'Mastery Unlocked!',
        subtitle: 'You completed the course with style.',
      ),
    ];
    final style = styles[Random().nextInt(styles.length)];

    return Dialog(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Maya(style.action, size: 128),
            const SizedBox(height: 20),
            Text(
              style.title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(style.subtitle, style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 28),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () => context.router.maybePop(),
                child: const Text('Practice Again'),
              ),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () async {
                await context.router.maybePop();
                await context.router.maybePop();
              },
              child: const Text('Back to path'),
            ),
          ],
        ),
      ),
    );
  }
}

class _CelebrationStyle {
  final String action;
  final String title;
  final String subtitle;

  const _CelebrationStyle({
    required this.action,
    required this.title,
    required this.subtitle,
  });
}
