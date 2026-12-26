import 'dart:ui';

import 'package:words625/domain/story.dart';

import 'engine/story_mouth.dart';

abstract interface class StoryStage {
  set reducedMotion(bool value);
  bool tapScene(Offset point);
  void beginBeat(StoryBeat beat);
  void fireCue(String cueId, {bool glow = false});
  void talk(String speaker, double seconds);
  void shapeMouth(String speaker, StoryMouth mouth);
  void hush();
  void showBubble(StoryBeat? beat);
  void close();
  void update(double dt);
  void render(Canvas canvas);
}
