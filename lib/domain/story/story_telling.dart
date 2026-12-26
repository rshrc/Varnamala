import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:words625/domain/story/story_line.dart';
import 'package:words625/domain/story/story_scene.dart';
import 'package:words625/domain/story/story_string.dart';

part 'story_telling.freezed.dart';
part 'story_telling.g.dart';

/// One language's telling of a story scene: the words for every beat.
@Freezed(toJson: false)
abstract class StoryTelling with _$StoryTelling {
  const factory StoryTelling({
    /// The scene this tells, such as `s1e01`.
    required String scene,

    /// BCP-47, such as `kn` or `hi`.
    required String lang,

    /// ISO 15924, such as `Knda` or `Deva`.
    required String script,

    /// AI-written and not yet checked by a native speaker. Shown with a beta
    /// label and a way to report a mistake.
    @JsonKey(name: 'review', fromJson: _isBeta) required bool isBeta,

    /// Titles, teases and names, by key (`s1e01.title`, `name.raju`).
    @Default({}) Map<String, StoryString> strings,

    /// The line for each beat, by beat id.
    @JsonKey(name: 'beats') required Map<String, StoryLine> lines,
  }) = _StoryTelling;

  const StoryTelling._();

  factory StoryTelling.fromJson(Map<String, dynamic> json) =>
      _$StoryTellingFromJson(json);

  /// Everything wrong with this telling against [scene], empty when it fits.
  List<String> problemsAgainst(StoryScene scene) => [
    if (this.scene != scene.id) 'telling is for ${this.scene}, not ${scene.id}',
    for (final beat in scene.beats)
      if (!lines.containsKey(beat.id)) 'no line for beat ${beat.id}',
    for (final id in lines.keys)
      if (!scene.beats.any((beat) => beat.id == id))
        'line for unknown beat $id',
    for (final MapEntry(key: id, value: line) in lines.entries) ...[
      for (final token in line.tokens)
        if (token.cue != null && !scene.cues.containsKey(token.cue))
          '$id: unknown cue ${token.cue}',
      if (!line.chunksCoverTokens)
        '$id: chunks do not cover every token once, in order',
    ],
  ];
}

bool _isBeta(Object? review) =>
    review is! Map || review['status'] != 'approved';
