import 'package:freezed_annotation/freezed_annotation.dart';

part 'story_morpheme.freezed.dart';
part 'story_morpheme.g.dart';

/// A meaningful part of a word: `uur` (town), `ige` (to).
@Freezed(toJson: false)
abstract class StoryMorpheme with _$StoryMorpheme {
  const factory StoryMorpheme({
    @JsonKey(name: 'r') required String roman,

    /// Shared grammar code: `DIR`, `NEG`, `Q` ...
    @JsonKey(name: 'fn') String? function,
  }) = _StoryMorpheme;

  factory StoryMorpheme.fromJson(Map<String, dynamic> json) =>
      _$StoryMorphemeFromJson(json);
}
