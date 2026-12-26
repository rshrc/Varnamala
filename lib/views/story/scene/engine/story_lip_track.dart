import 'package:words625/domain/story.dart';
import 'package:words625/views/story/scene/engine/story_lip_cue.dart';
import 'package:words625/views/story/scene/engine/story_mouth.dart';
import 'package:words625/views/story/scene/engine/story_sound.dart';

/// How a speaker's mouth moves through a recorded line.
///
/// A recording says when each word starts and ends, not each sound, so a
/// word's time is shared out between its sounds. The mouth shuts wherever the
/// voice pauses.
class StoryLipTrack {
  /// The track of [line]. Empty when the line has no timings.
  factory StoryLipTrack.of(StoryLine line) {
    final track = StoryLipTrack._();
    if (!line.isTimed) return track;
    for (final (i, token) in line.tokens.indexed) {
      track._say(token);
      final pauses =
          i == line.tokens.length - 1 ||
          line.tokens[i + 1].time!.start - token.time!.end >= _pauseMs;
      if (pauses) track._shape(token.time!.end, StoryMouth.closed);
    }
    return track;
  }

  StoryLipTrack._();

  /// A gap between words this long is a pause.
  static const _pauseMs = 90;

  /// A shape held for less than this is a flicker, not a mouth.
  static const _shortestMs = 45;

  final List<StoryLipCue> _cues = [];

  /// The changes of shape, in order.
  Iterable<StoryLipCue> get cues => _cues;

  void _say(StoryToken token) {
    final sounds = StorySound.of(token.roman);
    final shares = sounds.fold(0.0, (sum, sound) => sum + sound.share);
    final msPerShare = (token.time!.end - token.time!.start) / shares;
    var at = token.time!.start.toDouble();
    for (final sound in _visible(sounds, msPerShare)) {
      _shape(at.round(), sound.mouth);
      at += sound.share * msPerShare;
    }
  }

  void _shape(int ms, StoryMouth mouth) {
    if (_cues.isEmpty || _cues.last.mouth != mouth) {
      _cues.add(StoryLipCue(ms, mouth));
    }
  }

  /// [sounds] without the ones too short to see, whose time goes to the sound
  /// before. The first sound always stays, and so do closed lips: those are
  /// what a viewer misses.
  static List<StorySound> _visible(List<StorySound> sounds, double msPerShare) {
    final visible = [sounds.first];
    for (final sound in sounds.skip(1)) {
      final flickers =
          sound.mouth != StoryMouth.closed &&
          sound.share * msPerShare < _shortestMs;
      if (flickers || sound.mouth == visible.last.mouth) {
        visible.last = visible.last.lengthenedBy(sound.share);
      } else {
        visible.add(sound);
      }
    }
    return visible;
  }
}
