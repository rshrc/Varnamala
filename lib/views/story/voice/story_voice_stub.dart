import 'package:words625/views/story/voice/story_take.dart';

/// Off the web there is no player: every recording is refused, and the
/// reader falls back to the device voice.
class StoryVoice {
  StoryVoice({int keep = 12});

  Future<StoryTake> start(
    String url, {
    double rate = 1,
    List<int>? clip,
    bool flowsOn = false,
  }) => Future.error(UnsupportedError('Story recordings play on the web only'));

  bool get held => false;
  void hold() {}
  void resume() {}
  set rate(double value) {}
  void prefetch(Iterable<String> urls) {}
  void unlock() {}
  void settle() {}
  void stop() {}
  void dispose() {}
}
