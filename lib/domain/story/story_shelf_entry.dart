import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:words625/domain/story/story_string.dart';

part 'story_shelf_entry.freezed.dart';
part 'story_shelf_entry.g.dart';

/// One episode as the Stories tab lists it: enough for its card and its
/// search, without the scene or the telling.
///
/// Read from `assets/stories/<series>/shelf.<lang>.json`, which
/// tool/story_build.rb writes beside the episodes. The tab used to load every
/// episode in full - every panel, beat and line - to show a column of titles.
@Freezed(toJson: false)
abstract class StoryShelfEntry with _$StoryShelfEntry {
  const factory StoryShelfEntry({
    /// The episode, as the catalogue names it: `s2e01`.
    required String id,

    /// Its title in the telling's language; null if the telling has none.
    StoryString? title,

    /// How many lines are spoken in it.
    required int lines,

    /// Not yet checked by a native speaker. Shown with a beta badge.
    @JsonKey(name: 'beta') required bool isBeta,
  }) = _StoryShelfEntry;

  factory StoryShelfEntry.fromJson(Map<String, dynamic> json) =>
      _$StoryShelfEntryFromJson(json);
}
