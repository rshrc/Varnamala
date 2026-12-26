import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:words625/core/enums.dart';
import 'package:words625/di/injection.dart';
import 'package:words625/domain/exercise/interactive_exercise.dart';
import 'package:words625/service/speech_service.dart';
import 'package:words625/service/word_scripts.dart';
import 'package:words625/views/app_motion.dart';
import 'package:words625/views/lesson/components/list_lesson.dart';
import 'package:words625/views/lesson/exercises/exercise_evaluation.dart';
import 'package:words625/views/lesson/exercises/widgets/exercise_choice_tile.dart';
import 'package:words625/views/lesson/exercises/widgets/exercise_picture_tile.dart';
import 'package:words625/views/theme.dart';

/// Teaches one word against one picture.
///
/// Renders all three directions of [PictureChoiceExercise]: picture to word,
/// word to picture, and sound to picture. They share a view because they share
/// a shape, and splitting them would mean three copies of the verdict painting.
class PictureChoiceExerciseView extends StatefulWidget {
  const PictureChoiceExerciseView({
    required this.exercise,
    required this.onChanged,
    this.evaluation,
    super.key,
  });

  final PictureChoiceExercise exercise;
  final ValueChanged<ExerciseResponse?> onChanged;
  final ExerciseEvaluation? evaluation;

  @override
  State<PictureChoiceExerciseView> createState() =>
      PictureChoiceExerciseViewState();
}

class PictureChoiceExerciseViewState extends State<PictureChoiceExerciseView> {
  String? selectedId;

  @override
  void initState() {
    super.initState();
    _prepareWords();
  }

  @override
  void didUpdateWidget(PictureChoiceExerciseView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.exercise != oldWidget.exercise) _prepareWords();
  }

  void _prepareWords() {
    final exercise = widget.exercise;
    final language = targetLanguageNamed(exercise.promptLanguage);
    if (language == null || !getIt.isRegistered<SpeechService>()) return;
    getIt<SpeechService>().prepareWords(language, [
      if (exercise.promptWord case final word?) word,
      if (!exercise.optionsArePictures)
        for (final option in exercise.options) option.text,
    ]);
  }

  void select(String optionId) {
    setState(() => selectedId = optionId);
    widget.onChanged(ChoiceExerciseResponse(optionId));
  }

  AnswerMark markFor(String optionId) =>
      widget.evaluation?.markForOption(
        optionId,
        widget.exercise.correctOptionId,
      ) ??
      AnswerMark.none;

  @override
  Widget build(BuildContext context) {
    final exercise = widget.exercise;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Prompt(exercise: exercise).arrive(context, delayMs: 35),
        SizedBox(height: context.appColors.illustrated ? 18 : 24),
        if (exercise.optionsArePictures)
          _PictureOptions(
            options: exercise.options,
            selectedId: selectedId,
            markFor: markFor,
            onSelect: select,
          )
        else if (context.appColors.illustrated)
          _WordOptions(
            exercise: exercise,
            selectedId: selectedId,
            markFor: markFor,
            onSelect: select,
          )
        else
          for (final option in exercise.options)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: ExerciseChoiceTile(
                text: option.text,
                selected: selectedId == option.id,
                mark: markFor(option.id),
                onTap: () => select(option.id),
              ),
            ),
      ],
    );
  }
}

class _WordOptions extends StatelessWidget {
  const _WordOptions({
    required this.exercise,
    required this.selectedId,
    required this.markFor,
    required this.onSelect,
  });
  final PictureChoiceExercise exercise;
  final String? selectedId;
  final AnswerMark Function(String) markFor;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    final language = targetLanguageNamed(exercise.promptLanguage);
    final options = exercise.options;
    return FutureBuilder<Map<String, dynamic>>(
      future: loadWordScripts(DefaultAssetBundle.of(context), language),
      builder: (context, snapshot) => LayoutBuilder(
        builder: (context, bounds) {
          final grid =
              context.appColors.scene == AppScene.orbit &&
              bounds.maxWidth >= 276 &&
              MediaQuery.textScalerOf(context).scale(16) <= 20 &&
              options.every((o) => o.text.length <= 11);
          final width = grid ? (bounds.maxWidth - 12) / 2 : bounds.maxWidth;
          return Wrap(
            spacing: 12,
            runSpacing: 10,
            children: [
              for (final (i, option) in options.indexed)
                SizedBox(
                  width: width,
                  child: ExerciseChoiceTile(
                    number: i + 1,
                    text: option.text,
                    compact: grid,
                    script: snapshot.data?[option.text] as String?,
                    listen: language == null
                        ? null
                        : () => getIt<SpeechService>().speak(
                            option.text,
                            language: language,
                          ),
                    selected: selectedId == option.id,
                    mark: markFor(option.id),
                    onTap: () => onSelect(option.id),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

/// The picture, the word, or the speaker on its own.
class _Prompt extends StatelessWidget {
  const _Prompt({required this.exercise});

  final PictureChoiceExercise exercise;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (context.appColors.illustrated &&
            exercise.promptArt != null &&
            exercise.promptLabel != null) ...[
          Text(
            '“${exercise.promptLabel}”?',
            textAlign: TextAlign.center,
            style: Theme.of(
              context,
            ).textTheme.headlineSmall?.copyWith(color: context.appAccent),
          ),
          const SizedBox(height: 12),
          SizedBox.square(
            dimension: MediaQuery.sizeOf(context).height <= 760 ? 108 : 132,
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Theme.of(
                  context,
                ).colorScheme.primary.withValues(alpha: .08),
                border: context.appColors.scene == AppScene.orbit
                    ? Border.all(
                        color: context.appAccent.withValues(alpha: .35),
                      )
                    : null,
              ),
              child: Padding(
                padding: const EdgeInsets.all(9),
                child: SvgPicture.asset(
                  exercise.promptArt!.endsWith('/water.svg')
                      ? 'assets/images/scene_cup.svg'
                      : exercise.promptArt!,
                  excludeFromSemantics: true,
                ),
              ),
            ),
          ),
        ] else if (exercise.promptArt case final art?) ...[
          SizedBox(
            height: 132,
            child: Semantics(
              image: true,
              label: exercise.promptLabel,
              child: SvgPicture.asset(
                art,
                excludeFromSemantics: true,
                fit: BoxFit.contain,
              ),
            ),
          ),
          const SizedBox(height: 12),
        ],
        if (exercise.promptWord case final word?) ...[
          Text(
            word,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: context.appAccent,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12),
          SpeakButton(
            sentence: word,
            language: targetLanguageNamed(exercise.promptLanguage),
          ),
        ] else if (!context.appColors.illustrated &&
            exercise.promptLabel != null)
          Text(
            exercise.promptLabel!,
            textAlign: TextAlign.center,
            style: Theme.of(
              context,
            ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
          ),
      ],
    );
  }
}

/// The options as a grid of drawings.
///
/// A max-extent delegate rather than a fixed column count, so the grid gains a
/// column on a tablet instead of inflating four tiles to the size of a hand.
class _PictureOptions extends StatelessWidget {
  const _PictureOptions({
    required this.options,
    required this.selectedId,
    required this.markFor,
    required this.onSelect,
  });

  final List<ExerciseOption> options;
  final String? selectedId;
  final AnswerMark Function(String optionId) markFor;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: options.length,
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 190,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 1,
      ),
      itemBuilder: (context, index) {
        final option = options[index];
        return ExercisePictureTile(
          art: option.art!,
          label: option.text,
          selected: selectedId == option.id,
          mark: markFor(option.id),
          onTap: () => onSelect(option.id),
        );
      },
    );
  }
}
