import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:words625/domain/story/story_beat.dart';
import 'package:words625/domain/story/story_cast.dart';
import 'package:words625/domain/story/story_cue.dart';
import 'package:words625/domain/story/story_panel.dart';

part 'story_scene.freezed.dart';
part 'story_scene.g.dart';

/// The language-neutral half of a story episode: what is drawn, what moves,
/// and in what order the story's moments happen.
///
/// A scene holds no human-language text, only ids. Everything a learner reads
/// comes from a `StoryTelling`, one per language, so a scene is drawn and
/// animated once and serves every language. See `stories/README.md`.
@Freezed(toJson: false)
abstract class StoryScene with _$StoryScene {
  const factory StoryScene({
    required String id,
    required String series,
    required List<StoryPanel> panels,

    /// Named scene actions (`raju.shrug`, `meter.tap`): the shared vocabulary
    /// between the art and every telling's words.
    required Map<String, StoryCue> cues,
    required List<StoryBeat> beats,

    /// How each character sounds. Language-neutral: Raju is a gruff older
    /// man in every telling.
    @Default({}) Map<String, StoryCast> cast,
  }) = _StoryScene;

  const StoryScene._();

  factory StoryScene.fromJson(Map<String, dynamic> json) =>
      _$StorySceneFromJson(json);

  StoryPanel panel(String id) => panels.firstWhere((panel) => panel.id == id);

  List<StoryBeat> beatsIn(String panelId) =>
      beats.where((beat) => beat.panel == panelId).toList();
}
