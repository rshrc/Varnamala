import 'package:freezed_annotation/freezed_annotation.dart';

part 'story_placement.freezed.dart';
part 'story_placement.g.dart';

/// A character standing somewhere in a panel.
@Freezed(toJson: false)
abstract class StoryPlacement with _$StoryPlacement {
  const factory StoryPlacement({
    required String id,
    required String rig,

    /// How they stand: `standing`, `in_auto`, `arms_crossed` ...
    required String pose,

    /// Horizontal position as a fraction of the panel's width.
    required double x,
  }) = _StoryPlacement;

  factory StoryPlacement.fromJson(Map<String, dynamic> json) =>
      _$StoryPlacementFromJson(json);
}
