import 'package:freezed_annotation/freezed_annotation.dart';

part 'story_progress.freezed.dart';
part 'story_progress.g.dart';

/// How far a learner has watched one episode, in one language.
///
/// Kept on the device by `StoryProgressStore`, written as each line starts,
/// and read by the Stories tab for its "Continue watching" card and the
/// marks on each episode.
@freezed
abstract class StoryProgress with _$StoryProgress {
  const factory StoryProgress({
    /// The episode, as the catalogue names it: `s2e03`.
    required String episode,

    /// The line last started, counting from 0 among the lines the reader
    /// plays. Where Continue picks up.
    required int line,

    /// How many lines the reader plays in this episode.
    required int lines,

    /// Played to the end at least once. Stays true if it is read again.
    @Default(false) bool finished,

    /// When a line of it last started: the newest is the one to continue.
    required DateTime watchedAt,
  }) = _StoryProgress;

  const StoryProgress._();

  /// How far through, from 0 to 1. A finished episode is all the way.
  double get fraction =>
      finished ? 1 : (lines <= 0 ? 0 : ((line + 1) / lines).clamp(0, 1));

  factory StoryProgress.fromJson(Map<String, dynamic> json) =>
      _$StoryProgressFromJson(json);
}
