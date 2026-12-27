import '../scene/story_stage.dart';
import '../scene/rive/story_rive_cast.dart';

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:words625/courses/story.dart';
import 'package:words625/di/injection.dart';
import 'package:words625/domain/story.dart';
import 'package:words625/service/speech_service.dart';
import 'package:words625/views/story/story_delivery.dart';
import 'package:words625/views/story/reader/story_line_performance.dart';
import 'package:words625/views/story/scene/story_panel_game.dart';
import 'package:words625/views/story/scene/staging/story_backdrops.dart';
import 'package:words625/views/story/voice/story_take.dart';
import 'package:words625/views/story/voice/story_voice.dart';

/// The state of an episode being read: which line is playing, which panel
/// is on screen, and how the learner has set the page up.
///
/// Lines play one after another on their own (autoplay), like a radio play,
/// and stop at the cliffhanger. Nothing plays until the first tap, because a
/// browser only lets audio start from one.
class StoryReaderController extends ChangeNotifier {
  StoryReaderController({
    required this.story,
    required bool reducedMotion,
    SpeechService? speech,
    StoryVoice? voice,
    StoryVoice? wordVoice,
    StoryProgressStore? progress,
    int resumeAt = 0,
  }) : _speech = speech ?? getIt<SpeechService>(),
       _progress =
           progress ??
           (getIt.isRegistered<StoryProgressStore>()
               ? getIt<StoryProgressStore>()
               : null),
       _voice = voice ?? StoryVoice(),
       _wordVoice = wordVoice ?? StoryVoice(keep: 24),
       // A setter of the same name also updates the game, so no initializing formal.
       // ignore: prefer_initializing_formals
       _reducedMotion = reducedMotion {
    final drawn = [
      for (final panel in story.scene.panels)
        if (StoryRiveCast.supports(story.scene) ||
            storyDrawnBackdrops.contains(panel.background))
          panel.id,
    ];
    beats = [for (final id in drawn) ...story.scene.beatsIn(id)];
    // Opened from "Continue watching": wait on the line the learner
    // reached, in its own picture, for the tap that plays it.
    _resumeAt = resumeAt.clamp(0, beats.length - 1);
    _panelId = _resumeAt > 0 ? beats[_resumeAt].panel : drawn.first;
    _game = _gameFor(_panelId);
    final language = story.language;
    _hasDeviceVoice = language == null
        ? Future.value(false)
        : _speech.hasNativeVoice(language);
    _prefetchFrom(_resumeAt);
  }

  final StoryEpisode story;

  /// Where the learner is in each story; null in tests that do not track it.
  final StoryProgressStore? _progress;

  /// The line the first tap plays: 0, or where Continue picks up.
  late final int _resumeAt;

  /// Opened part-way through, and not yet started: the main button says
  /// Continue rather than Start.
  bool get resuming => !started && _resumeAt > 0;

  /// The lines played, in order: every beat in a panel whose set is drawn.
  late final List<StoryBeat> beats;

  final SpeechService _speech;

  /// Recorded lines, and recorded words said on their own. Separate, so a
  /// word tapped mid-line does not cut the line off.
  final StoryVoice _voice;
  final StoryVoice _wordVoice;
  late final Future<bool> _hasDeviceVoice;

  /// The speeds a learner can pick, in the order the button steps through
  /// them. Slower than 0.7 and the voices start to smear.
  static const speeds = [1.0, 0.85, 0.7];

  /// How many lines ahead to download while one plays.
  static const _lookahead = 3;

  late StoryStage _game;
  late String _panelId;
  bool _reducedMotion;

  int _index = -1;

  /// Its own notifier, not [notifyListeners]: it changes on every spoken
  /// word, and only the line being spoken draws it. Notifying the controller
  /// rebuilt the whole reader - app bar, picture, every line, controls -
  /// several times a second.
  final _chunk = ValueNotifier(0);
  bool _finished = false;
  bool _lineDone = false;
  bool _autoplay = true;
  double _speed = speeds.first;
  bool _pictureOnly = false;
  bool _translations = true;
  StorySpelling _spelling = StorySpelling.casual;

  StoryLinePerformance? _performance;
  Timer? _breath;
  bool _disposed = false;

  // ---------------------------------------------------------------- state

  /// The picture on screen.
  StoryStage get game => _game;
  String get panelId => _panelId;
  StoryPanel get panel => story.scene.panel(_panelId);

  /// The line playing or last played; -1 before the first tap.
  int get index => _index;
  bool get started => _index >= 0;
  StoryBeat? get currentBeat => started ? beats[_index] : null;

  /// The chunk of the current line being spoken.
  int get chunk => _chunk.value;

  /// [chunk], for the one widget that follows it word by word.
  ValueListenable<int> get chunkListenable => _chunk;

  /// The learner has played past the last line.
  bool get finished => _finished;
  bool get atLastLine => _index == beats.length - 1;
  bool get autoplay => _autoplay;

  /// How fast the recordings play: 1 is as recorded, below 1 slower at the
  /// same pitch.
  double get speed => _speed;

  /// The words are hidden: listen and watch.
  bool get pictureOnly => _pictureOnly;

  /// The English beneath each line. On by default; off for a challenge.
  bool get translations => _translations;
  StorySpelling get spelling => _spelling;

  StoryLine lineFor(StoryBeat beat) => story.telling.lines[beat.id]!;

  /// The episode after this one, if there is one yet.
  String? get nextEpisode {
    final episodes = StoryCatalogue.byId(story.scene.series).episodes;
    final at = episodes.indexOf(story.scene.id);
    return at < 0 || at == episodes.length - 1 ? null : episodes[at + 1];
  }

  set reducedMotion(bool value) {
    _reducedMotion = value;
    _game.reducedMotion = value;
  }

  // ---------------------------------------------------------------- moving

  /// Starts, moves on a line, or finishes: whatever the main button means now.
  void next() {
    if (!started) {
      play(_resumeAt);
    } else if (_finished) {
      play(0);
    } else if (!atLastLine) {
      play(_index + 1);
    } else {
      _stop();
      _finished = true;
      _game.showBubble(null);
      _progress?.finished(
        story.telling.lang,
        story.scene.id,
        lines: beats.length,
      );
      notifyListeners();
    }
  }

  void previous() {
    if (_index > 0) play(_index - 1);
  }

  void replay() {
    if (started && !_finished) play(_index);
  }

  /// Plays line [index], moving the picture to its panel.
  ///
  /// With [carryOn] the line follows the one before it in the same take,
  /// which is still playing: the recording is left running and this line
  /// takes it over.
  void play(int index, {bool carryOn = false}) {
    final beat = beats[index];
    _enterPanel(beat.panel);
    // Every line starts from a tap or from autoplay after one, so this runs
    // inside the first tap, which is when iPhone Safari allows audio.
    _voice.unlock();
    _wordVoice.unlock();
    _stop(keepVoice: carryOn);
    _index = index;
    _chunk.value = 0;
    _finished = false;
    _lineDone = false;
    _progress?.reached(
      story.telling.lang,
      story.scene.id,
      line: index,
      lines: beats.length,
    );
    notifyListeners();

    _game.beginBeat(beat);
    _game.showBubble(_pictureOnly ? beat : null);
    for (final cue in beat.onStart) {
      _game.fireCue(cue);
    }
    _perform(beat);
    _prefetchFrom(index + 1);
    // The words on screen, so a tapped one is said the moment it is tapped.
    _wordVoice.prefetch([
      for (final token in lineFor(beat).tokens) ?story.wordAudioFor(token),
    ]);
  }

  Future<void> _perform(StoryBeat beat) async {
    final line = lineFor(beat);
    final performance = _performance = StoryLinePerformance(
      beat: beat,
      line: line,
      game: _game,
      voice: _voice,
      speech: _speech,
      hasDeviceVoice: _hasDeviceVoice,
      recording: story.audioFor(line),
      language: story.language,
      casting: _castingFor(beat.speaker),
      rate: _speed,
      flowsOn: _flowsOn(beat),
      onChunk: (chunk) => _chunk.value = chunk,
    );
    await performance.run();
    if (performance.cancelled || _disposed) return;
    _lineDone = true;
    if (_flowsOn(beat)) {
      // Straight on, in this same event: the take is still playing.
      play(_index + 1, carryOn: true);
      return;
    }
    // Left playing for a next line that is no longer coming: autoplay was
    // turned off while this one played.
    _voice.settle();
    _playOnAfterBreath(beat);
  }

  /// Whether the line after [beat] carries straight on in the same take,
  /// with no breath and no wait for the learner, so the recording should
  /// not pause between them.
  bool _flowsOn(StoryBeat beat) {
    if (!_autoplay || _finished || atLastLine) return false;
    if (!_sameTake(beat, beats[_index + 1])) return false;
    // The cow holds the next line back while she crosses.
    return !(beat.onEnd.contains('cow.leave') && !_reducedMotion);
  }

  /// With autoplay on, the next line follows after a breath: short for a
  /// reply, longer for a cut to a new picture. The last line is the
  /// cliffhanger, and waits for the learner.
  void _playOnAfterBreath(StoryBeat beat) {
    if (!_autoplay || atLastLine) return;
    final following = beats[_index + 1];
    final breath = _sameTake(beat, following)
        ? Duration
              .zero // the take's own pause between them is the breath
        : following.panel == beat.panel
        ? storyLineBreath
        : storyPanelBreath;
    // A slower story breathes slower too, as the take's own pauses do.
    var delay = breath * (1 / _speed);
    // The cow starts crossing at the end of the last line at the signal.
    // Let her clear the road before autoplay cuts to the doorstep.
    if (beat.onEnd.contains('cow.leave') && !_reducedMotion) {
      final crossing = Duration(
        milliseconds: story.scene.cues['cow.leave']!.ms,
      );
      if (crossing > delay) delay = crossing;
    }
    _breath = Timer(delay, () {
      if (_autoplay && !_disposed) next();
    });
  }

  /// Whether [a] and [b] are lines of one scene recorded in one take, so
  /// [b] carries on from where [a] stopped.
  bool _sameTake(StoryBeat a, StoryBeat b) {
    final lineA = lineFor(a);
    final lineB = lineFor(b);
    return lineA.clip != null &&
        lineB.clip != null &&
        lineA.audio == lineB.audio &&
        lineA.clip!.last == lineB.clip!.first;
  }

  /// Stops the line playing, its timers, and every voice; with [keepVoice],
  /// every voice but the take the next line carries on in.
  void _stop({bool keepVoice = false}) {
    _performance?.cancel();
    _performance = null;
    _breath?.cancel();
    _nextAfterWord = false;
    _wordTicket++; // a word being said no longer resumes anything
    _speech.stop();
    if (!keepVoice) _voice.stop();
    _game.hush();
  }

  void _enterPanel(String panelId) {
    if (panelId == _panelId) return;
    _game.close();
    _panelId = panelId;
    _game = _gameFor(panelId);
  }

  StoryStage _gameFor(String panelId) => StoryRiveCast.supports(story.scene)
      ? StoryRiveCast(
          scene: story.scene,
          panel: story.scene.panel(panelId),
          reducedMotion: _reducedMotion,
        )
      : StoryPanelGame(
          scene: story.scene,
          panel: story.scene.panel(panelId),
          reducedMotion: _reducedMotion,
        );

  /// Starts downloading the recordings of the lines from [index] on, so the
  /// next one plays the moment it is reached. Lines of a scene recorded in
  /// one take share its file, so this counts files, not lines.
  void _prefetchFrom(int index) => _voice.prefetch(
    {for (final beat in beats.skip(index)) ?story.audioFor(lineFor(beat))}
        .take(_lookahead),
  );

  /// The device voice for [speaker], from the scene's cast. Each character
  /// gets their own variant, so on a device with several voices for the
  /// language nobody shares one.
  SpeechCasting? _castingFor(String speaker) {
    final cast = story.scene.cast;
    final role = cast[speaker];
    if (role == null) return null;
    return SpeechCasting(
      male: role.gender == 'male',
      variant: cast.keys.toList().indexOf(speaker),
      pitch: role.pitch,
      rate: role.rate,
    );
  }

  // ---------------------------------------------------------------- settings

  /// Steps to the next speed in [speeds]. A line already playing changes
  /// speed where it is; it does not start again.
  void cycleSpeed() {
    _speed = speeds[(speeds.indexOf(_speed) + 1) % speeds.length];
    _voice.rate = _speed;
    notifyListeners();
  }

  void toggleAutoplay() {
    _autoplay = !_autoplay;
    notifyListeners();
    if (_autoplay && _lineDone && !_finished && started) next();
  }

  void togglePictureOnly() {
    _pictureOnly = !_pictureOnly;
    _game.showBubble(_pictureOnly && !_finished ? currentBeat : null);
    notifyListeners();
  }

  void toggleTranslations() {
    _translations = !_translations;
    notifyListeners();
  }

  void toggleSpelling() {
    _spelling = _spelling == StorySpelling.casual
        ? StorySpelling.precise
        : StorySpelling.casual;
    notifyListeners();
  }

  // ---------------------------------------------------------------- words

  /// A tapped word: its picture moves, and it is said.
  void tapWord(StoryToken token) {
    final cue = token.cue;
    if (cue != null) _game.fireCue(cue, glow: true);
    sayWord(token);
  }

  /// Says [token] on its own, pausing the story around it: the line stops
  /// where it is, the word is said, and after a beat the line carries on
  /// from the same spot. Several words tapped in a row keep it paused until
  /// the last is said.
  Future<void> sayWord(StoryToken token) async {
    final ticket = ++_wordTicket;
    final held = _performance?.hold() ?? false;
    if (_breath?.isActive ?? false) {
      _breath!.cancel(); // the next line waits for the word too
      _nextAfterWord = true;
    }
    await _sayWordAlone(token);
    if (ticket != _wordTicket || _disposed) return; // another word since
    await Future<void>.delayed(_afterWord * (1 / _speed));
    if (ticket != _wordTicket || _disposed) return;
    if (held) _performance?.resume();
    if (_nextAfterWord) {
      _nextAfterWord = false;
      if (_autoplay && _lineDone && !_finished) next();
    }
  }

  /// The beat between a tapped word and the story carrying on, so the two
  /// do not run into each other.
  static const _afterWord = Duration(milliseconds: 300);

  /// Bumped by every word said; a word that finds it changed was followed
  /// by another, which resumes the story instead.
  int _wordTicket = 0;

  /// A tapped word cut the pause between lines short; the next line
  /// follows the word.
  bool _nextAfterWord = false;

  /// [token]'s recording if it has one, else the device voice.
  Future<void> _sayWordAlone(StoryToken token) async {
    final recording = story.wordAudioFor(token);
    if (recording != null) {
      try {
        _wordVoice.unlock();
        await (await _wordVoice.start(recording, rate: _speed)).done;
        return;
      } on StorySuperseded {
        return; // another word was tapped
      } catch (_) {
        // A missing or unplayable file falls through to the device voice.
      }
    }
    if (await _hasDeviceVoice) {
      await _speech.speak(token.native, language: story.language);
    }
  }

  // ---------------------------------------------------------------- reporting

  /// A prefilled GitHub issue about the line on screen.
  Uri get mistakeReport {
    final beat = currentBeat?.id ?? 'none';
    final episode = story.scene.id;
    final lang = story.telling.lang;
    return Uri.https('github.com', '/rshrc/Varnamala/issues/new', {
      'title': 'Katha $episode ($lang): mistake in $beat',
      'body':
          'Episode: ${story.scene.series}/$episode\nTelling: $lang\n'
          'Beat: $beat\n\nWhat is wrong, and what should it say?\n',
      'labels': 'katha',
    });
  }

  @override
  void dispose() {
    _disposed = true;
    _stop();
    _voice.dispose();
    _wordVoice.dispose();
    _game.close();
    _chunk.dispose();
    super.dispose();
  }
}
