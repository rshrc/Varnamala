import 'package:freezed_annotation/freezed_annotation.dart';

part 'word_memory.freezed.dart';
part 'word_memory.g.dart';

/// What Match Madness remembers about one word, between runs.
///
/// [box] is a Leitner box: a clean match moves a word up one (at most once a
/// run, so knowing it has to last), a miss moves it down. A word in box
/// [masteredBox] or higher is mastered and comes round less often.
@freezed
abstract class WordMemory with _$WordMemory {
  const factory WordMemory({
    @Default(0) int box,
    @Default(0) int seen,
    @Default(0) int misses,

    /// The run it was last matched in, so the longest-unseen come back first.
    @Default(0) int lastRun,
  }) = _WordMemory;

  const WordMemory._();

  static const int masteredBox = 4;
  static const int topBox = 5;

  factory WordMemory.fromJson(Map<String, dynamic> json) =>
      _$WordMemoryFromJson(json);

  bool get isNew => seen == 0;
  bool get isMastered => box >= masteredBox;

  /// Missed before and not yet climbed back.
  bool get isTricky => misses > 0 && box <= 1;
}
