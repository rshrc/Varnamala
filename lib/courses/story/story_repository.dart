import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:words625/courses/story/story_audio.dart';
import 'package:words625/courses/story/story_episode.dart';
import 'package:words625/courses/story/story_word_index.dart';
import 'package:words625/domain/story.dart';

/// Loads story episodes: the scene and telling from the app bundle (compiled
/// from `stories/` by tool/story_build.rb), the voices from the language's
/// site.
class StoryRepository {
  StoryRepository({AssetBundle? bundle, StoryWordIndex? wordIndex})
    : _bundle = bundle ?? rootBundle,
      _wordIndex = wordIndex ?? _sharedWordIndex;

  final AssetBundle _bundle;
  final StoryWordIndex _wordIndex;

  /// One word index for the app, so every screen shares its fetches.
  static final _sharedWordIndex = StoryWordIndex();

  static const _root = 'assets/stories';

  /// Loads [episode] of [series] as told in [lang]. Throws a
  /// [FormatException] if the telling does not fit the scene.
  Future<StoryEpisode> load({
    required String series,
    required String episode,
    required String lang,
  }) async {
    final dir = '$_root/$series/$episode';
    final scene = StoryScene.fromJson(await _json('$dir/$episode.scene.json'));
    final telling = StoryTelling.fromJson(
      await _json('$dir/tellings/$lang.telling.json'),
    );
    final problems = telling.problemsAgainst(scene);
    if (problems.isNotEmpty) {
      throw FormatException(
        '$series/$episode/$lang does not fit its scene:\n${problems.join('\n')}',
      );
    }
    final audioBase = StoryAudio.baseFor(lang);
    return StoryEpisode(
      scene: scene,
      telling: telling,
      audioBase: audioBase,
      words: await _wordIndex.at(audioBase),
    );
  }

  /// What the Stories tab lists for [series] in [lang]: each episode's
  /// title, length and review status, by episode id. One small file, read
  /// and decoded once per session, rather than every episode in full.
  Future<Map<String, StoryShelfEntry>> shelf({
    required String series,
    required String lang,
  }) {
    final key = '$series/$lang';
    // The value is kept, not the future: a finished future answers in the zone
    // it was made in, which a later caller may not share.
    if (_shelves[key] case final loaded?) return Future.value(loaded);
    return _loading[key] ??= _loadShelf(key, series, lang);
  }

  static final Map<String, Map<String, StoryShelfEntry>> _shelves = {};
  static final Map<String, Future<Map<String, StoryShelfEntry>>> _loading = {};

  Future<Map<String, StoryShelfEntry>> _loadShelf(
    String key,
    String series,
    String lang,
  ) async {
    try {
      final json = await _json('$_root/$series/shelf.$lang.json');
      final episodes = [
        for (final entry in json['episodes'] as List)
          StoryShelfEntry.fromJson((entry as Map).cast<String, dynamic>()),
      ];
      return _shelves[key] = {
        for (final episode in episodes) episode.id: episode,
      };
    } finally {
      // Loaded or failed, the next caller reads the value or tries again.
      _loading.remove(key);
    }
  }

  Future<Map<String, dynamic>> _json(String path) async =>
      (jsonDecode(await _bundle.loadString(path)) as Map)
          .cast<String, dynamic>();
}
