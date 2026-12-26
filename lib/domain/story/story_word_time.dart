import 'package:freezed_annotation/freezed_annotation.dart';

part 'story_word_time.freezed.dart';

/// When a word is spoken in its line's recording, in milliseconds.
@freezed
abstract class StoryWordTime with _$StoryWordTime {
  const factory StoryWordTime({required int start, required int end}) =
      _StoryWordTime;
}

/// Reads a word time as the content stores it: `[start, end]`.
class StoryWordTimeConverter
    implements JsonConverter<StoryWordTime?, List<dynamic>?> {
  const StoryWordTimeConverter();

  @override
  StoryWordTime? fromJson(List<dynamic>? json) => switch (json) {
    [final int start, final int end] => StoryWordTime(start: start, end: end),
    _ => null,
  };

  @override
  List<int>? toJson(StoryWordTime? time) =>
      time == null ? null : [time.start, time.end];
}
