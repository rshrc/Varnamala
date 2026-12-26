import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:words625/domain/story/story_placement.dart';
import 'package:words625/domain/story/story_prop.dart';

part 'story_panel.freezed.dart';
part 'story_panel.g.dart';

/// One picture of an episode: a set, who stands in it, and what is in it.
@Freezed(toJson: false)
abstract class StoryPanel with _$StoryPanel {
  const factory StoryPanel({
    required String id,

    /// The set, such as `bg.street_auto`.
    required String background,
    @Default([]) List<StoryPlacement> characters,
    @Default([]) List<StoryProp> props,
  }) = _StoryPanel;

  factory StoryPanel.fromJson(Map<String, dynamic> json) =>
      _$StoryPanelFromJson(json);
}
