import 'package:words625/views/story/scene/engine/story_mouth.dart';

/// The moment, in ms into a line, when the mouth takes a new shape.
class StoryLipCue {
  const StoryLipCue(this.ms, this.mouth);

  final int ms;
  final StoryMouth mouth;
}
