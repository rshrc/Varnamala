import 'package:flutter/material.dart';
import 'package:words625/application/interactive_lesson_engine.dart';
import 'package:words625/application/lesson/answer_reveal.dart';
import 'package:words625/core/enums.dart';
import 'package:words625/core/responsive.dart';
import 'package:words625/core/stable_hash.dart';
import 'package:words625/views/app_motion.dart';
import 'package:words625/views/lesson/components/answer_card.dart';
import 'package:words625/views/theme.dart';
import 'package:words625/views/widgets/maya.dart';

/// Praise is rotated so a lesson does not say the same word nine times.
///
/// The pick is derived from the exercise id rather than a `Random`, so the
/// wording is stable across the rebuilds a feedback frame triggers instead of
/// flickering between words while the panel animates in.
const List<String> _praise = [
  'Nice!',
  'Excellent!',
  'You got it!',
  'Perfect!',
  'Well done!',
  'That is right!',
  'Exactly!',
  'Beautiful!',
  'Very good!',
  'Brilliant!',
  'Yes, that is it!',
  'Lovely!',
];

const List<String> _consolation = [
  'Not quite',
  'Almost there',
  'Close one',
  'Nearly',
  'Not this time',
];

/// Maya's reaction, and the right answer when the learner needs it.
class InteractiveFeedbackPanel extends StatelessWidget {
  const InteractiveFeedbackPanel({
    required this.engine,
    this.language,
    super.key,
  });

  final InteractiveLessonEngine engine;

  /// For hearing the answer and showing its script.
  final TargetLanguage? language;

  static const double _mayaSize = 68;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final exercise = engine.currentExercise;
    final correct = engine.lastAttempt!.correct;
    // A forgiven typo is still a win: the verdict stays green and the panel
    // just shows the learner how the word is written.
    final typo = engine.lastAttempt!.spellingCorrection != null;
    final words = correct ? _praise : _consolation;
    final answer = AnswerReveal.of(exercise);
    final showAnswer = typo || !correct;
    final line = showAnswer
        ? typo
              ? 'It is spelled like this'
              : 'Correct answer'
        : [answer.text, ?answer.meaning].join(' · ');

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 4),
      child: ContentBounds(
        gutter: false,
        child: Semantics(
          liveRegion: true,
          child: Column(
            children: [
              Row(
                children: [
                  Maya(
                    correct ? 'correct' : 'glasses',
                    size: _mayaSize,
                  ).emphasize(context, reward: true),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 10),
                        Text(
                          typo
                              ? 'Almost!'
                              : words[stableHash32(exercise.id) % words.length],
                          style: text.headlineSmall?.copyWith(
                            fontSize: 26,
                            height: 1.15,
                            color: correct
                                ? context.appFill(context.appSuccess)
                                : context.appDanger,
                          ),
                        ),
                        Text(
                          line,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: text.titleSmall?.copyWith(
                            color: context.appTextSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (showAnswer) ...[
                const SizedBox(height: 10),
                AnswerCard(
                  answer,
                  language: language,
                ).arrive(context, delayMs: 60),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
