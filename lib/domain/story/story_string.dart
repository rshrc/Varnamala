import 'package:freezed_annotation/freezed_annotation.dart';

part 'story_string.freezed.dart';
part 'story_string.g.dart';

/// A short piece of text in a telling: a title, a tease, a name.
@Freezed(toJson: false)
abstract class StoryString with _$StoryString {
  const factory StoryString({
    @JsonKey(name: 'n') required String native,
    @JsonKey(name: 'r') required String roman,

    /// In English.
    @JsonKey(name: 'g') String? gloss,
  }) = _StoryString;

  factory StoryString.fromJson(Map<String, dynamic> json) =>
      _$StoryStringFromJson(json);
}
