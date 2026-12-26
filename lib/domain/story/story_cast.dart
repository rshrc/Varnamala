import 'package:freezed_annotation/freezed_annotation.dart';

part 'story_cast.freezed.dart';
part 'story_cast.g.dart';

/// A character's voice, as far as a device voice can be cast: who they are
/// ([gender]), and where they sit relative to the plain voice.
@Freezed(toJson: false)
abstract class StoryCast with _$StoryCast {
  const factory StoryCast({
    /// `male` or `female`.
    required String gender,
    @Default(1.0) double pitch,
    @Default(1.0) double rate,
  }) = _StoryCast;

  factory StoryCast.fromJson(Map<String, dynamic> json) =>
      _$StoryCastFromJson(json);
}
