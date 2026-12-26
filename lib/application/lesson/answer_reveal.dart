import 'package:words625/domain/exercise/interactive_exercise.dart';

/// The right answer as something to learn from: how it is said, and what it
/// means.
class AnswerReveal {
  const AnswerReveal(this.text, {this.meaning, this.spoken});

  factory AnswerReveal.of(InteractiveExercise exercise) {
    final answer = exercise.correctAnswerLabel;
    return switch (exercise) {
      // The label is a word or a picture's name. The word is what is taught.
      PictureChoiceExercise(:final explanation) => switch (explanation.split(
        ' - ',
      )) {
        [final word, final meaning] => AnswerReveal(
          word,
          meaning: meaning,
          spoken: word,
        ),
        _ => AnswerReveal(answer),
      },
      FillBlankTextExercise(:final wordMeaning, :final clue) => AnswerReveal(
        answer,
        meaning: wordMeaning ?? clue,
        spoken: answer,
      ),
      FillBlankChoiceExercise(
        :final beforeBlank,
        :final afterBlank,
        :final clue,
      ) =>
        _spoken('$beforeBlank $answer $afterBlank', clue),
      WordBankExercise(:final sourceText) => _spoken(answer, sourceText),
      SentenceOrderExercise(:final translation) => _spoken(answer, translation),
      // Translating into English: the answer is the meaning.
      ChoiceExercise(:final sentence, :final explanation)
          when explanation == answer =>
        AnswerReveal(answer, meaning: sentence, spoken: sentence),
      ChoiceExercise(:final explanation) => _spoken(answer, explanation),
      _ => AnswerReveal(answer),
    };
  }

  static AnswerReveal _spoken(String text, String meaning) {
    final tidy = text.replaceAll(RegExp(r'\s+'), ' ').trim();
    return AnswerReveal(
      tidy,
      meaning: meaning.isEmpty ? null : meaning,
      spoken: tidy,
    );
  }

  final String text;
  final String? meaning;

  /// What the speaker button says, in the language being learned.
  final String? spoken;
}
