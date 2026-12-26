import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:words625/domain/story/story_cue_step.dart';

part 'story_cue.freezed.dart';
part 'story_cue.g.dart';

/// A named scene action: someone (or something) makes a move.
@Freezed(toJson: false)
abstract class StoryCue with _$StoryCue {
  const factory StoryCue({
    /// The character or prop that moves.
    required String target,

    /// A named move from the shared move library: `wave`, `nod`, `shrug` ...
    required String anim,

    /// How long the move takes, in milliseconds.
    required int ms,

    /// A sound played with it, such as `sfx.thud`.
    String? sfx,

    /// Cues that follow this one, each so many milliseconds after it: a
    /// bowler's run-up, then the ball, the swing, the stumps, the cheer.
    @Default([]) List<StoryCueStep> then,
  }) = _StoryCue;

  factory StoryCue.fromJson(Map<String, dynamic> json) =>
      _$StoryCueFromJson(json);
}
