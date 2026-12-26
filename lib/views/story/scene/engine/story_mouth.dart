/// The shapes a speaking mouth takes, one for each family of sounds. The Rive
/// cast has a drawing of each, under the same name.
enum StoryMouth {
  /// m, b and p, and every pause.
  closed(0.04),

  /// a, as in "aunty".
  a(1),

  /// e and i, and the consonants made behind the teeth.
  e(0.42),
  o(0.72),

  /// u, and v and w.
  u(0.34);

  const StoryMouth(this.openness);

  /// How far open it is, 0 to 1, for a face that has one mouth to open and
  /// shut.
  final double openness;
}
