import 'dart:ui';

/// The story art palette: five colours plus paper, from `01-VISION.md` §10.
///
/// These colours belong to the *drawing* and are fixed the way pixels in a
/// picture are fixed, so they are not theme roles. The reader around the
/// picture - text, buttons, the spotlight band - takes its colours from the
/// app theme like every other screen.
abstract final class StoryInk {
  static const paper = Color(0xFFF6F1E7);
  static const ink = Color(0xFF22262A);
  static const teal = Color(0xFF1F727E);
  static const marigold = Color(0xFFE8A33D);
  static const brick = Color(0xFFB5523B);
  static const leaf = Color(0xFF6E8B4E);

  // Skin is the one thing the five colours cannot supply; everything else
  // here is a mix of the palette with paper or ink.
  static const skinWarm = Color(0xFFC68A5E);
  static const skinDeep = Color(0xFF8E5B3C);

  static final khaki = Color.lerp(marigold, paper, 0.42)!;
  static final khakiShade = Color.lerp(khaki, ink, 0.18)!;
  static final windshield = Color.lerp(teal, paper, 0.55)!;
  static final marigoldShade = Color.lerp(marigold, ink, 0.2)!;
  static final brickShade = Color.lerp(brick, ink, 0.25)!;
  static final leafShade = Color.lerp(leaf, ink, 0.3)!;
}

/// The scene's fixed drawing space. The reader scales it to whatever room it
/// gives the picture, so art is authored once at this size.
const double storyWorldWidth = 400;

const double storyWorldHeight = 260;
