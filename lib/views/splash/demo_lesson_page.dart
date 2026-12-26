// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:auto_route/auto_route.dart';

// Project imports:
import 'package:words625/routing/leave_page.dart';
import 'package:words625/core/responsive.dart';
import 'package:words625/service/demo_lesson_service.dart';
import 'package:words625/views/theme.dart';
import 'package:words625/views/lesson/exercises/exercise_evaluation.dart';
import 'package:words625/views/lesson/exercises/widgets/exercise_choice_tile.dart';

@RoutePage()
class DemoLessonPage extends StatefulWidget {
  const DemoLessonPage({
    required this.initialQuestion,
    required this.service,
    super.key,
  });

  final DemoQuestion initialQuestion;
  final DemoLessonService service;

  @override
  State<DemoLessonPage> createState() => _DemoLessonPageState();
}

class _DemoLessonPageState extends State<DemoLessonPage> {
  late DemoQuestion _question = widget.initialQuestion;
  String? _selectedAnswer;
  bool _checked = false;
  bool _loading = false;

  bool get _isCorrect => _selectedAnswer == _question.correctAnswer;

  Future<void> _nextDemo() async {
    setState(() => _loading = true);
    try {
      final question = await widget.service.loadRandomQuestion();
      await widget.service.recordStart();
      if (!mounted) return;
      setState(() {
        _question = question;
        _selectedAnswer = null;
        _checked = false;
      });
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        leading: CloseButton(onPressed: () => context.router.leave()),
        title: const Text('Quick demo'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Text(
                'Demo #${widget.service.count}',
                style: Theme.of(context).textTheme.labelMedium,
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: ContentBounds(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Wrap(
                          spacing: 10,
                          runSpacing: 8,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 7,
                              ),
                              decoration: BoxDecoration(
                                color: colors.primaryContainer,
                                borderRadius: BorderRadius.circular(
                                  VarnamalaTheme.radiusRound,
                                ),
                              ),
                              child: Text(
                                '${_question.language} · ${_question.nativeLanguage}',
                                style: Theme.of(context).textTheme.labelMedium
                                    ?.copyWith(
                                      color: colors.onPrimaryContainer,
                                      fontWeight: FontWeight.w700,
                                    ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 7,
                              ),
                              decoration: BoxDecoration(
                                color: colors.tertiaryContainer,
                                borderRadius: BorderRadius.circular(
                                  VarnamalaTheme.radiusRound,
                                ),
                              ),
                              child: Text(
                                'Basics · Level ${_question.level}',
                                style: Theme.of(context).textTheme.labelMedium
                                    ?.copyWith(
                                      color: colors.onTertiaryContainer,
                                      fontWeight: FontWeight.w700,
                                    ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 28),
                        Text(
                          _question.prompt,
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                        const SizedBox(height: 18),
                        Container(
                          padding: const EdgeInsets.all(18),
                          decoration: ShapeDecoration(
                            color: context.appSurface,
                            shape: context.appCardShape(),
                          ),
                          child: Text(
                            _question.sentence,
                            style: Theme.of(
                              context,
                            ).textTheme.titleLarge?.copyWith(height: 1.35),
                          ),
                        ),
                        const SizedBox(height: 18),
                        ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: _question.options.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 10),
                          itemBuilder: (context, index) {
                            final option = _question.options[index];
                            final selected = option == _selectedAnswer;
                            final correct =
                                _checked && option == _question.correctAnswer;
                            final incorrect = _checked && selected && !correct;
                            return IgnorePointer(
                              ignoring: _checked,
                              child: ExerciseChoiceTile(
                                number: index + 1,
                                text: option,
                                selected: selected,
                                mark: correct
                                    ? (selected
                                          ? AnswerMark.correct
                                          : AnswerMark.revealed)
                                    : incorrect
                                    ? AnswerMark.wrong
                                    : AnswerMark.none,
                                onTap: () =>
                                    setState(() => _selectedAnswer = option),
                              ),
                            );
                          },
                        ),
                        if (_checked) ...[
                          const SizedBox(height: 8),
                          Text(
                            _isCorrect ? 'Correct!' : 'The correct answer is:',
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(
                                  color: _isCorrect
                                      ? context.appSuccess
                                      : colors.error,
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                          if (!_isCorrect)
                            Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: Text(_question.correctAnswer),
                            ),
                          if (_question.translation case final translation?)
                            Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: Text(
                                translation,
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                            ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                FilledButton(
                  onPressed: _loading || (!_checked && _selectedAnswer == null)
                      ? null
                      : _checked
                      ? _nextDemo
                      : () => setState(() => _checked = true),
                  child: _loading
                      ? const SizedBox.square(
                          dimension: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(
                          _checked ? 'Try another language' : 'Check answer',
                        ),
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.shield_outlined,
                      size: 16,
                      color: context.appInfo,
                    ),
                    const SizedBox(width: 7),
                    Flexible(
                      child: Text(
                        'Demo answers and progress are never sent to Firebase. '
                        'Only this device keeps the number of demos started.',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
