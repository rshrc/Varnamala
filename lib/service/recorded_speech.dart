import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

import 'package:words625/core/enums.dart';
import 'package:words625/core/logger.dart';
import 'package:words625/courses/course_audio/course_audio_index.dart';
import 'package:words625/views/story/voice/story_take.dart';
import 'package:words625/views/story/voice/story_voice.dart';

/// Plays a lesson line's recording, when it has one.
///
/// [SpeechService] asks here first and reads with the device voice only when
/// [play] says there is nothing to play. The browser plays through the stories'
/// player, which already knows how to get past iPhone Safari's autoplay
/// rules; other platforms use audioplayers. Neither player is made until
/// something plays, so tests never touch a plugin.
class RecordedSpeech {
  RecordedSpeech({CourseAudioIndex? index})
    : _index = index ?? CourseAudioIndex();

  final CourseAudioIndex _index;
  StoryVoice? _web;
  AudioPlayer? _native;

  StoryVoice get _browser => _web ??= StoryVoice(keep: 8);

  /// Fetches [language]'s index ahead, so the first tap plays at once.
  void prepare(TargetLanguage language) => unawaited(_index.load(language));

  // Warm only the visible question, within the browser player's cache.
  Future<void> prepareWords(
    TargetLanguage language,
    Iterable<String> words,
  ) async {
    if (!kIsWeb) return;
    await _index.load(language);
    _browser.prefetch(
      words
          .toSet()
          .take(8)
          .map((word) => _index.addressOf(word, language))
          .whereType<String>(),
    );
  }

  /// Whether [text] has a recording, once [language]'s index is in.
  Future<bool> has(String text, TargetLanguage language) async =>
      await _index.resolve(text, language) != null;

  /// Lets a recording start after an await. Call it from the tap itself,
  /// before anything is awaited: iPhone Safari allows sound only there.
  void unlock() {
    if (kIsWeb) _browser.unlock();
  }

  /// Plays [text]'s recording at [rate] and returns true once it is playing
  /// (or, with [untilDone], once it has finished). Returns false when there is
  /// no recording or it would not play, so the caller can read it instead.
  Future<bool> play(
    String text,
    TargetLanguage language, {
    double rate = 1,
    bool untilDone = false,
  }) async {
    try {
      final address = await _index.resolve(text, language);
      if (address == null) return false;
      if (kIsWeb) {
        final take = await _browser.start(address, rate: rate);
        if (untilDone) await take.done;
      } else {
        final player = _native ??= AudioPlayer();
        await player.stop();
        await player.setPlaybackRate(rate);
        final finished = player.onPlayerComplete.first;
        await player.play(UrlSource(address));
        if (untilDone) await finished;
      }
      return true;
    } on StorySuperseded {
      // Another tap took over; that one is speaking.
      return true;
    } catch (error) {
      logger.w(
        'Recording would not play, reading instead: $text',
        error: error,
      );
      return false;
    }
  }

  Future<void> stop() async {
    _web?.stop();
    await _native?.stop();
  }
}
