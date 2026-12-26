import 'package:words625/views/story/scene/engine/story_mouth.dart';

/// An actor with a mouth. The scene talks to every character through this,
/// whichever way they are drawn.
abstract interface class StorySpeaker {
  /// Speaks for up to [seconds]. The mouth moves by itself until
  /// [shapeMouth] says which sound it is making.
  void talk(double seconds);

  /// Holds the mouth in the shape of one sound, until the next one or [hush].
  void shapeMouth(StoryMouth mouth);

  /// Stops speaking.
  void hush();
}
