import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:words625/core/enums.dart';
import 'package:words625/core/logger.dart';
import 'package:words625/domain/story.dart';
import 'package:words625/service/speech_service.dart';
import 'package:words625/views/story/story_delivery.dart';
import 'package:words625/views/story/scene/engine/story_lip_track.dart';
import 'package:words625/views/story/scene/story_stage.dart';
import 'package:words625/views/story/voice/story_take.dart';
import 'package:words625/views/story/voice/story_voice.dart';

/// Says one line of a story, the way a person would.
///
/// From its [recording] when it has one: the highlight, the cues and the lips
/// follow the word timings, measured against the player's own position, so
/// nothing moves until sound does and a line that stalls to buffer holds its
/// place. Otherwise with the device voice, one sentence at a time, paced by
/// an estimate of how long each word takes.
///
/// A performance runs once. [cancel] stops it at its next step; whoever
/// awaits [run] is released.
class StoryLinePerformance {
  StoryLinePerformance({
    required this.beat,
    required this.line,
    required this.game,
    required this.voice,
    required this.speech,
    required this.hasDeviceVoice,
    required this.onChunk,
    this.recording,
    this.language,
    this.casting,
    this.rate = 1,
    this.flowsOn = false,
  });

  /// How fast the recording plays: below 1 is slower, at the same pitch.
  final double rate;

  /// The next line carries on in the same take straight after this one, so
  /// the recording keeps playing past this line's end rather than pausing.
  final bool flowsOn;

  final StoryBeat beat;
  final StoryLine line;
  final StoryStage game;
  final StoryVoice voice;
  final SpeechService speech;

  /// Whether the device can read the language natively. Native script handed
  /// to an English voice is worse than silence.
  final Future<bool> hasDeviceVoice;

  /// Called as the highlight moves to each chunk of the line.
  final ValueChanged<int> onChunk;

  /// The line's recording, if it has one.
  final String? recording;
  final TargetLanguage? language;
  final SpeechCasting? casting;

  final List<Timer> _timers = [];
  bool _cancelled = false;

  bool get cancelled => _cancelled;

  /// Says the line. Completes when it has been said, or cancelled.
  Future<void> run() async {
    final recording = this.recording;
    if (recording != null && line.isTimed) {
      try {
        await _playRecording(recording);
        return;
      } on StorySuperseded {
        return; // a newer line took the voice
      } catch (error) {
        logger.w('Story: recording failed, using the device voice: $error');
        if (_cancelled) return;
      }
    }
    await _speak();
  }

  void cancel() {
    _cancelled = true;
    for (final timer in _timers) {
      timer.cancel();
    }
    _timers.clear();
  }

  Future<void> _playRecording(String recording) async {
    final take = await voice.start(
      recording,
      clip: line.clip,
      rate: rate,
      flowsOn: flowsOn,
    );
    if (_cancelled) return;

    final moments = _Timeline();
    final fired = {...beat.onStart};
    for (final (c, chunk) in line.chunks.indexed) {
      moments.at(line.tokens[chunk.first].time!.start, () => onChunk(c));
      for (final token in chunk.map((i) => line.tokens[i])) {
        final cue = token.cue;
        if (cue != null && fired.add(cue)) {
          moments.at(token.time!.start, () => game.fireCue(cue, glow: true));
        }
      }
    }
    if (!beat.isNarration) {
      for (final sentence in line.sentences()) {
        final from = line.tokens[sentence.first].time!.start;
        final to = line.tokens[sentence.last].time!.end;
        _spoken.add((from, to));
        moments
          ..at(
            from - _lipLeadMs,
            () =>
                game.talk(beat.speaker, (to - from + _lipLeadMs) / 1000 / rate),
          )
          ..at(to, game.hush);
      }
      for (final cue in StoryLipTrack.of(line).cues) {
        moments.at(
          cue.ms - _lipLeadMs,
          () => game.shapeMouth(beat.speaker, cue.mouth),
        );
      }
    }

    // A frame's worth of polling: highlights land within 16ms of the word.
    final poll = Timer.periodic(const Duration(milliseconds: 16), (_) {
      if (!_cancelled) moments.playUntil(take.positionMs);
    });
    _timers.add(poll);
    moments.playUntil(take.positionMs);
    _take = take;

    // The line is over when the recording says so. The ceiling only covers a
    // browser that never reports the end, and waits again while the line is
    // held for a tapped word.
    final ceiling = Duration(
      milliseconds: (line.tokens.last.time!.end / rate).round() + 4000,
    );
    while (true) {
      final over = await take.done
          .then((_) => true)
          .timeout(ceiling, onTimeout: () => false);
      if (over || !voice.held) break;
    }
    _take = null;
    poll.cancel();
    if (_cancelled) return;
    moments.playRest(); // anything timed past the recording's last sample
    _finish();
  }

  /// A mouth takes its shape just before the sound comes out of it.
  static const _lipLeadMs = 40;

  /// The recording playing, while it plays.
  StoryTake? _take;

  /// When each sentence is spoken, in ms into the line: the lips move
  /// through these.
  final List<(int, int)> _spoken = [];

  /// Pauses the line mid-word, to say a tapped word on its own. The
  /// highlight stands still with the recording. False if there is nothing
  /// playing to pause: the line has ended, or reads with the device voice.
  bool hold() {
    if (_take == null || _cancelled) return false;
    voice.hold();
    game.hush();
    return true;
  }

  /// Carries on from where [hold] paused, lips and all.
  void resume() {
    final take = _take;
    if (take == null || _cancelled || !voice.held) return;
    final at = take.positionMs;
    for (final (from, to) in _spoken) {
      if (from <= at && at < to) {
        game.talk(beat.speaker, (to - at) / 1000 / rate);
      }
    }
    voice.resume();
  }

  Future<void> _speak() async {
    final voiced = await hasDeviceVoice;
    final tone = storyTones[beat.delivery] ?? SpeechTone.plain;
    final sentences = line.sentences();
    final fired = {...beat.onStart};

    for (final (s, sentence) in sentences.indexed) {
      if (_cancelled) return;

      var at = 0;
      for (final (c, chunk) in line.chunks.indexed) {
        if (chunk.first < sentence.first || chunk.first > sentence.last) {
          continue;
        }
        _after(at, () => onChunk(c));
        for (final token in chunk.map((i) => line.tokens[i])) {
          final cue = token.cue;
          if (cue != null && fired.add(cue)) {
            _after(at + 120, () => game.fireCue(cue, glow: true));
          }
          at += (_estimatedMs(token) / tone.rate).round();
        }
      }

      if (voiced) {
        // The voice decides how long the lips move; the estimate is only a
        // ceiling in case the engine never reports that it finished.
        final ceiling = Duration(milliseconds: at * 3 + 3000);
        if (!beat.isNarration) {
          game.talk(beat.speaker, ceiling.inMilliseconds / 1000);
        }
        await speech
            .speak(
              sentence.native,
              language: language,
              tone: tone,
              casting: casting,
              waitUntilSpoken: true,
            )
            .timeout(ceiling, onTimeout: () {});
      } else {
        if (!beat.isNarration) game.talk(beat.speaker, at / 1000);
        await Future<void>.delayed(Duration(milliseconds: at));
      }
      if (_cancelled) return;
      game.hush();
      if (s < sentences.length - 1) {
        await Future<void>.delayed(storySentencePause);
      }
    }
    if (_cancelled) return;
    _finish();
  }

  void _finish() {
    game.hush();
    for (final cue in beat.onEnd) {
      game.fireCue(cue);
    }
  }

  void _after(int ms, VoidCallback action) => _timers.add(
    Timer(Duration(milliseconds: ms), () {
      if (!_cancelled) action();
    }),
  );

  /// Rough reading time for a word, for a line with no recording.
  static int _estimatedMs(StoryToken token) =>
      (240 + 46 * token.roman.length).clamp(380, 900);
}

/// Things to do at moments in a recording, done in order as the recording
/// reaches them. Moments at the same time keep the order they were added.
class _Timeline {
  final List<({int ms, int order, VoidCallback action})> _moments = [];
  int _next = 0;
  bool _sorted = false;

  void at(int ms, VoidCallback action) =>
      _moments.add((ms: ms, order: _moments.length, action: action));

  /// Does everything due by [positionMs] that has not been done yet.
  void playUntil(int positionMs) {
    if (!_sorted) {
      _moments.sort(
        (a, b) => a.ms != b.ms ? a.ms.compareTo(b.ms) : a.order - b.order,
      );
      _sorted = true;
    }
    while (_next < _moments.length && _moments[_next].ms <= positionMs) {
      _moments[_next++].action();
    }
  }

  void playRest() => playUntil(1 << 30);
}
