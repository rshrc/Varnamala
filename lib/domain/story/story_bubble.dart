import 'package:freezed_annotation/freezed_annotation.dart';

part 'story_bubble.freezed.dart';
part 'story_bubble.g.dart';

/// A speech bubble made of pictures, for the mute test: someone who reads none
/// of the language must still follow the scene. Icons and digits only, never
/// words, so one bubble serves every language.
@Freezed(toJson: false)
abstract class StoryBubble with _$StoryBubble {
  const factory StoryBubble({@Default([]) List<String> icons, String? digits}) =
      _StoryBubble;

  factory StoryBubble.fromJson(Map<String, dynamic> json) =>
      _$StoryBubbleFromJson(json);
}
