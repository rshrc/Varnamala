import 'package:freezed_annotation/freezed_annotation.dart';

part 'story_prop.freezed.dart';
part 'story_prop.g.dart';

/// Something in a panel that is not a character: a meter, a signal, a cooker.
@Freezed(toJson: false)
abstract class StoryProp with _$StoryProp {
  const factory StoryProp({
    required String id,

    /// What to draw, such as `prop.auto_meter`.
    required String asset,

    /// `<character>.<part>` the prop is mounted on, such as `raju.auto`.
    String? attach,
  }) = _StoryProp;

  factory StoryProp.fromJson(Map<String, dynamic> json) =>
      _$StoryPropFromJson(json);
}
