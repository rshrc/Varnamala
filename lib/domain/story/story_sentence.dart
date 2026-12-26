import 'package:freezed_annotation/freezed_annotation.dart';

part 'story_sentence.freezed.dart';

/// One sentence of a line: token indices [first] to [last], and its native
/// text to speak.
@freezed
abstract class StorySentence with _$StorySentence {
  const factory StorySentence({
    required int first,
    required int last,
    required String native,
  }) = _StorySentence;
}
