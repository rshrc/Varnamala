import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:streaming_shared_preferences/streaming_shared_preferences.dart';
import 'package:words625/domain/story.dart';

/// What the Stories tab offers to carry on with: an episode, and how far into
/// it the learner already is (null if they have not started it).
typedef StoryResume = ({String episode, StoryProgress? progress, bool upNext});

/// Where the learner is in each story, kept on this device.
///
/// The reader reports each line as it starts and each episode as it ends;
/// the Stories tab reads it back for "Continue watching" and for the marks
/// on each episode. One small JSON value per telling
/// (`storyProgress_<lang>`), read once and kept in memory.
class StoryProgressStore extends ChangeNotifier {
  StoryProgressStore(this._preferences, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final StreamingSharedPreferences _preferences;
  final DateTime Function() _clock;
  final Map<String, Map<String, StoryProgress>> _byTelling = {};

  static String _key(String lang) => 'storyProgress_$lang';

  /// Every episode of [lang] the learner has started, by episode id.
  Map<String, StoryProgress> of(String lang) =>
      Map.unmodifiable(_episodes(lang));

  /// Line [line] of [lines] in [episode] has started playing.
  void reached(
    String lang,
    String episode, {
    required int line,
    required int lines,
  }) {
    final before = _episodes(lang)[episode];
    _put(
      lang,
      StoryProgress(
        episode: episode,
        line: line,
        lines: lines,
        finished: before?.finished ?? false,
        watchedAt: _clock(),
      ),
    );
  }

  /// [episode] has been played to its end.
  void finished(String lang, String episode, {required int lines}) => _put(
    lang,
    StoryProgress(
      episode: episode,
      line: lines - 1,
      lines: lines,
      finished: true,
      watchedAt: _clock(),
    ),
  );

  /// What "Continue watching" should offer in [lang], whose episodes run in
  /// [order]: the episode last watched, if it is not finished; otherwise the
  /// first unfinished one after it ("Up next"). Null before anything has been
  /// watched, and once there is nothing left after the last one watched.
  StoryResume? resume(String lang, List<String> order) {
    final episodes = _episodes(lang);
    final last = episodes.values
        .where((progress) => order.contains(progress.episode))
        .fold<StoryProgress?>(
          null,
          (newest, each) =>
              newest == null || each.watchedAt.isAfter(newest.watchedAt)
              ? each
              : newest,
        );
    if (last == null) return null;
    if (!last.finished) {
      return (episode: last.episode, progress: last, upNext: false);
    }
    for (final episode in order.skip(order.indexOf(last.episode) + 1)) {
      final progress = episodes[episode];
      if (progress?.finished ?? false) continue;
      return (episode: episode, progress: progress, upNext: true);
    }
    return null;
  }

  Map<String, StoryProgress> _episodes(String lang) =>
      _byTelling[lang] ??= _read(lang);

  Map<String, StoryProgress> _read(String lang) {
    final raw = _preferences.getString(_key(lang), defaultValue: '').getValue();
    if (raw.isEmpty) return {};
    try {
      final episodes = (jsonDecode(raw) as Map)['episodes'] as Map;
      return {
        for (final MapEntry(:key, :value) in episodes.entries)
          key as String: StoryProgress.fromJson(
            (value as Map).cast<String, dynamic>(),
          ),
      };
    } catch (_) {
      // Written by an older build, or damaged: start the telling afresh
      // rather than fail to open the Stories tab.
      return {};
    }
  }

  void _put(String lang, StoryProgress progress) {
    final episodes = _episodes(lang)..[progress.episode] = progress;
    unawaited(
      _preferences.setString(
        _key(lang),
        jsonEncode({
          'episodes': {
            for (final each in episodes.values) each.episode: each.toJson(),
          },
        }),
      ),
    );
    notifyListeners();
  }
}
