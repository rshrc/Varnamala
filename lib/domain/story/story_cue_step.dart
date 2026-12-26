import 'package:freezed_annotation/freezed_annotation.dart';

part 'story_cue_step.freezed.dart';
part 'story_cue_step.g.dart';

/// A cue set off by another, [after] milliseconds later.
@Freezed(toJson: false)
abstract class StoryCueStep with _$StoryCueStep {
  const factory StoryCueStep({required String cue, required int after}) =
      _StoryCueStep;

  factory StoryCueStep.fromJson(Map<String, dynamic> json) =>
      _$StoryCueStepFromJson(json);
}
