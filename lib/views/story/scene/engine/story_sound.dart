import 'package:words625/views/story/scene/engine/story_mouth.dart';

/// One movement of the mouth within a word: its shape, and its share of the
/// time the word takes.
class StorySound {
  const StorySound(this.mouth, this.share);

  final StoryMouth mouth;
  final double share;

  StorySound lengthenedBy(double more) => StorySound(mouth, share + more);

  /// The sounds of a word in the stories' roman spelling. Neighbours with the
  /// same shape are one sound.
  static List<StorySound> of(String roman) {
    final sounds = <StorySound>[];
    for (final match in _spelling.allMatches(_plain(roman.toLowerCase()))) {
      for (final sound in _spelled(match[0]!)) {
        if (sounds.isNotEmpty && sounds.last.mouth == sound.mouth) {
          sounds.last = sounds.last.lengthenedBy(sound.share);
        } else {
          sounds.add(sound);
        }
      }
    }
    return sounds.isEmpty ? const [StorySound(StoryMouth.e, 1)] : sounds;
  }

  /// Spanish, Italian, German and French letters as the mouth shape they
  /// make: an accent changes the stress, not the shape, and `ä`, `ö` and `ü`
  /// are spread or rounded like the vowels they are drawn from.
  static String _plain(String word) =>
      word.replaceAllMapped(_accented, (m) => _plainLetter[m[0]!]!);

  static final _accented = RegExp('[áàâéèêëíìîïóòôöúùûüäñçß]');

  static const _plainLetter = {
    'á': 'a', 'à': 'a', 'â': 'a', 'ä': 'e', //
    'é': 'e', 'è': 'e', 'ê': 'e', 'ë': 'e', //
    'í': 'i', 'ì': 'i', 'î': 'i', 'ï': 'i', //
    'ó': 'o', 'ò': 'o', 'ô': 'o', 'ö': 'o', //
    'ú': 'u', 'ù': 'u', 'û': 'u', 'ü': 'u', //
    'ñ': 'n', 'ç': 's', 'ß': 's',
  };

  /// Glides and long vowels, then single vowels, then consonants: doubled or
  /// breathed (`kk`, `dh`), they are one movement.
  static final _spelling = RegExp(
    r'ai|au|aa|ee|ii|oo|uu|[aeiou]|([b-df-hj-np-tv-z])\1?h?',
  );

  /// Long vowels take the most time and consonants the least.
  static List<StorySound> _spelled(String letters) => switch (letters) {
    'ai' => const [
      StorySound(StoryMouth.a, 0.9),
      StorySound(StoryMouth.e, 0.7),
    ],
    'au' => const [
      StorySound(StoryMouth.a, 0.9),
      StorySound(StoryMouth.u, 0.7),
    ],
    'aa' => const [StorySound(StoryMouth.a, 1.7)],
    'ee' || 'ii' => const [StorySound(StoryMouth.e, 1.7)],
    'oo' => const [StorySound(StoryMouth.o, 1.7)],
    'uu' => const [StorySound(StoryMouth.u, 1.7)],
    'a' => const [StorySound(StoryMouth.a, 1)],
    'e' || 'i' => const [StorySound(StoryMouth.e, 1)],
    'o' => const [StorySound(StoryMouth.o, 1)],
    'u' => const [StorySound(StoryMouth.u, 1)],
    _ when 'mbp'.contains(letters[0]) => const [
      StorySound(StoryMouth.closed, 0.6),
    ],
    _ when 'vwf'.contains(letters[0]) => const [StorySound(StoryMouth.u, 0.45)],
    _ => const [StorySound(StoryMouth.e, 0.45)],
  };
}
