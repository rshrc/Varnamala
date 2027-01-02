import 'package:freezed_annotation/freezed_annotation.dart';

part 'learned_word.freezed.dart';

/// A word the learner has met on their course path, ready to be matched.
///
/// Built by `LearnedWords.fromPath` from the courses up to the node the learner
/// is on, so Match Madness only ever asks about words a lesson has shown them.
@freezed
abstract class LearnedWord with _$LearnedWord {
  const factory LearnedWord({
    /// Romanized, as the dictionary keys it: lower case, no punctuation.
    required String word,

    /// The English side of the pair, short enough for a tile.
    required String meaning,

    /// Where it was met: one step per level, counted along the whole path.
    /// Later steps were learned more recently.
    required int step,

    /// The word in its own script, where the language has a reviewed list.
    String? script,

    /// How the word is written where that is not just [word]: German nouns
    /// keep their capital (*Wasser*, not *wasser*).
    String? spelling,

    /// The First words picture for it, if it has one.
    String? art,

    /// From a level just past the learner's progress, added so a new learner
    /// has enough words for a board. Introduced last.
    @Default(false) bool isPreview,
  }) = _LearnedWord;

  const LearnedWord._();

  /// The word as a tile writes it.
  String get shown => spelling ?? word;
}
