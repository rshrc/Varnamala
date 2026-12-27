import 'dart:async';
import 'dart:collection';
import 'dart:js_interop';

import 'package:words625/views/story/voice/story_take.dart';

/// Plays the stories' recordings in the browser, without gaps and in sync.
///
/// - **Fetched ahead.** [prefetch] downloads the next lines into memory while
///   the current one plays, so starting a line never waits on the network.
/// - **Timed by the player.** A [StoryTake] reports the audio element's own
///   position, so word highlights cannot run ahead of a line that is still
///   buffering, or lag one that started early.
/// - **One element, unlocked once.** iPhone Safari lets an audio element play
///   on its own only after a tap has played it; [unlock] does that on the
///   first tap, and every later line reuses the same element.
class StoryVoice {
  StoryVoice({this.keep = 12});

  /// How many fetched recordings to hold in memory: a line is ~20 KB.
  final int keep;

  final _Audio _audio = _Audio();
  final LinkedHashMap<String, Future<String?>> _blobs = LinkedHashMap();
  bool _unlocked = false;

  /// Bumped by every [start] and [stop]: a recording that finds it changed
  /// has been replaced, and steps aside.
  int _generation = 0;
  Completer<void>? _started;
  Completer<void>? _ended;

  /// The recording the element is loaded with: the url [start] was given,
  /// and what was actually set (its blob: copy, or the url itself).
  String? _url;
  String? _source;
  Timer? _clipEnd;

  /// Plays [url] and returns once sound has actually started. Throws if it
  /// cannot play, or if another [start] or a [stop] replaced it first.
  ///
  /// [rate] below 1 slows it down; browsers keep the pitch.
  ///
  /// With [clip] (`[from, to]` in ms) only that stretch plays: a line inside
  /// a scene recorded in one take. The take's position is reported from
  /// `from`, and the take is "done" at `to`.
  ///
  /// A clip that begins where the previous one stopped carries straight on.
  /// With [flowsOn] this clip does not pause at its end at all: the next line
  /// is the next stretch of the same take, and its [start] takes the playing
  /// element over. Pausing and restarting at every line, with a rebuild of
  /// the reader in between, leaves a hole of tens of milliseconds on a laptop
  /// and far more on a phone, so a scene stutters instead of flowing.
  Future<StoryTake> start(
    String url, {
    double rate = 1,
    List<int>? clip,
    bool flowsOn = false,
  }) async {
    final from = clip?.first ?? 0;
    final to = clip?.last;
    final at = _audio.currentTime * 1000 - from;
    final sameTake = clip != null && _url == url;
    // Still playing past the previous clip's end: hand over without a gap.
    // It may have moved on a little while the reader caught up.
    final handOver =
        sameTake && _flowing && !_audio.paused && at > -250 && at < 3000;
    // Paused at the previous clip's end, which is where this one begins:
    // a little past it if the end check ran late, but never so far before
    // it that the previous line's last word would play again.
    final carryOn = handOver || (sameTake && at > -150 && at < 400);

    if (handOver) {
      _retire();
    } else {
      stop();
    }
    _flowing = false;
    final generation = _generation;
    final source = handOver ? _source! : (await _fetched(url) ?? url);
    if (generation != _generation) throw const StorySuperseded();

    final started = _started = Completer<void>();
    final ended = _ended = Completer<void>();
    // Stopped before playing errors [started]; nobody may be awaiting it yet.
    started.future.catchError((_) {});
    late final JSFunction onPlaying, onEnded, onError;
    void detach() {
      _clipEnd?.cancel();
      _clipEnd = null;
      _audio.removeEventListener('playing', onPlaying);
      _audio.removeEventListener('ended', onEnded);
      _audio.removeEventListener('error', onError);
      if (identical(_detach, detach)) _detach = null;
    }

    _detach = detach;
    onPlaying = ((JSAny? _) {
      if (!started.isCompleted) started.complete();
    }).toJS;
    onEnded = ((JSAny? _) {
      _flowing = false;
      detach();
      if (!ended.isCompleted) ended.complete();
    }).toJS;
    onError = ((JSAny? _) {
      _flowing = false;
      detach();
      if (!started.isCompleted) {
        started.completeError(StateError('could not play $url'));
      }
      if (!ended.isCompleted) ended.complete();
    }).toJS;
    _audio
      ..addEventListener('playing', onPlaying)
      ..addEventListener('ended', onEnded)
      ..addEventListener('error', onError);

    if (handOver) {
      started.complete();
      _setRate(rate);
    } else {
      try {
        if (!carryOn) {
          if (_source != source || clip == null) {
            _url = url;
            _source = source;
            _rate = null; // a new source resets the rate to the default
            _audio.src = source;
          }
          if (clip != null) await _seek(from, generation);
        }
        _setRate(rate);
        await _audio.play().toDart;
        await started.future.timeout(const Duration(seconds: 8));
      } catch (_) {
        detach();
        if (!ended.isCompleted) ended.complete();
        if (generation != _generation) throw const StorySuperseded();
        rethrow;
      }
      if (generation != _generation) throw const StorySuperseded();
    }

    if (to != null) {
      // Checked every few ms rather than on 'timeupdate', which browsers fire
      // only four times a second. The line ends in the silence before the
      // next, so stopping a frame late cuts nothing off.
      _clipEnd = Timer.periodic(const Duration(milliseconds: 8), (_) {
        if (_audio.currentTime * 1000 < to) return;
        if (flowsOn) {
          // The next line is already on its way: keep playing into it.
          _flowing = true;
          _overrun?.cancel();
          _overrun = Timer(const Duration(seconds: 2), () {
            // Nobody took the take over after all: do not let it run on
            // through lines nobody is showing.
            if (_flowing && generation == _generation) settle();
          });
        } else {
          _audio.pause();
        }
        detach();
        if (!ended.isCompleted) ended.complete();
      });
    }
    return StoryTake(
      position: () => (_audio.currentTime * 1000).round() - from,
      done: ended.future,
    );
  }

  /// The element is playing on past the end of a clip started with
  /// `flowsOn`, waiting for the next line's [start] to take it over.
  bool _flowing = false;
  Timer? _overrun;

  /// The rate last set, so a line that carries on in a playing take leaves
  /// the element's rate alone rather than writing the same value again.
  double? _rate;

  void _setRate(double rate) {
    if (_rate == rate) return;
    _rate = rate;
    _audio
      ..defaultPlaybackRate = rate
      ..playbackRate = rate;
  }

  /// Takes down the listeners of the recording playing now.
  void Function()? _detach;

  /// Releases whoever waits on the current recording, without touching the
  /// element: the next clip of the same take is about to carry on in it.
  void _retire() {
    _generation++;
    _held = false;
    _overrun?.cancel();
    _detach?.call();
    _clipEnd?.cancel();
    final started = _started;
    if (started != null && !started.isCompleted) {
      started.completeError(const StorySuperseded());
    }
    final ended = _ended;
    if (ended != null && !ended.isCompleted) ended.complete();
    _started = _ended = null;
  }

  /// Pauses a take left playing past its clip by `flowsOn`, when the next
  /// line is not going to carry on after all (autoplay was turned off while
  /// the line played). Otherwise does nothing.
  void settle() {
    if (!_flowing) return;
    _flowing = false;
    _overrun?.cancel();
    _audio.pause();
  }

  /// Moves to [ms] once the element knows the recording's length, which a
  /// seek needs.
  Future<void> _seek(int ms, int generation) async {
    if (_audio.readyState < 1) {
      final loaded = Completer<void>();
      final onLoaded = ((JSAny? _) {
        if (!loaded.isCompleted) loaded.complete();
      }).toJS;
      _audio.addEventListener('loadedmetadata', onLoaded);
      try {
        await loaded.future.timeout(const Duration(seconds: 8));
      } finally {
        _audio.removeEventListener('loadedmetadata', onLoaded);
      }
      if (generation != _generation) throw const StorySuperseded();
    }
    _audio.currentTime = ms / 1000;
  }

  bool _held = false;
  int _heldGeneration = -1;

  /// Whether the recording is paused by [hold], waiting to [resume].
  bool get held => _held;

  /// Pauses the recording where it is, without ending it: its take stays
  /// unfinished and its position stands still until [resume].
  void hold() {
    if (_held || _audio.paused) return;
    _held = true;
    _heldGeneration = _generation;
    _audio.pause();
  }

  /// Carries on from where [hold] paused, unless a [start] or [stop] has
  /// replaced that recording since.
  void resume() {
    if (!_held) return;
    _held = false;
    if (_heldGeneration != _generation) return;
    _audio.play().toDart.then((_) {}, onError: (_) {});
  }

  /// Changes the speed of what is playing now, without restarting it.
  /// Positions stay in the recording's own time, so highlights keep up.
  set rate(double value) => _setRate(value);

  /// Starts downloading [urls] now, so they play the moment they are asked
  /// for. Already-fetched ones are left alone.
  void prefetch(Iterable<String> urls) {
    for (final url in urls) {
      _fetched(url);
    }
  }

  /// Lets later recordings start without a tap. Call it from a tap, before
  /// any await.
  void unlock() {
    if (_unlocked) return;
    _unlocked = true;
    final generation = _generation;
    _url = _source = null;
    _rate = null;
    _audio.src = _silence;
    _audio.play().toDart.then((_) {
      // Only pause the silence: a line may already have taken over.
      if (generation == _generation) _audio.pause();
    }, onError: (_) {});
  }

  /// Stops the current recording; whoever awaits its start or end is
  /// released.
  void stop() {
    _retire();
    _flowing = false;
    _audio.pause();
  }

  void dispose() {
    stop();

    for (final blob in _blobs.values) {
      blob.then((url) {
        if (url != null) _revokeObjectUrl(url);
      });
    }
    _blobs.clear();
  }

  /// [url] downloaded into memory, as a blob: address; null if the download
  /// failed, in which case the player streams [url] directly.
  Future<String?> _fetched(String url) {
    final known = _blobs.remove(url);
    if (known != null) {
      _blobs[url] = known; // most recently used goes to the back
      return known;
    }
    final blob = _download(url);
    _blobs[url] = blob;
    while (_blobs.length > keep) {
      final oldest = _blobs.keys.first;
      _blobs.remove(oldest)!.then((old) {
        if (old != null) _revokeObjectUrl(old);
      });
    }
    return blob;
  }

  static Future<String?> _download(String url) async {
    try {
      final response = await _fetch(url).toDart;
      if (!response.ok) return null;
      return _createObjectUrl(await response.blob().toDart);
    } catch (_) {
      return null;
    }
  }

  /// A few milliseconds of silence, played once to unlock the element.
  static const _silence =
      'data:audio/wav;base64,UklGRigAAABXQVZFZm10IBAAAAABAAEAQB8AAEAfAAABAAgAZGF0YQQAAACAgICA';
}

@JS('Audio')
extension type _Audio._(JSObject _) implements JSObject {
  external factory _Audio();
  external set src(String value);
  external int get readyState;
  external bool get paused;
  external double get currentTime;
  external set currentTime(double value);
  external set playbackRate(double value);
  external set defaultPlaybackRate(double value);
  external JSPromise<JSAny?> play();
  external void pause();
  external void addEventListener(String type, JSFunction listener);
  external void removeEventListener(String type, JSFunction listener);
}

extension type _Response._(JSObject _) implements JSObject {
  external bool get ok;
  external JSPromise<JSObject> blob();
}

@JS('fetch')
external JSPromise<_Response> _fetch(String url);

@JS('URL.createObjectURL')
external String _createObjectUrl(JSObject blob);

@JS('URL.revokeObjectURL')
external void _revokeObjectUrl(String url);
