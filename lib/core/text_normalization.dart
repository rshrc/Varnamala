/// Strips punctuation a course word carries inside a sentence and lowercases
/// it so dictionary lookups match authored dictionary keys.
///
/// Letters are any script's letters, not just a-z: Spanish *está* and German
/// *Grüße* keep their accents, and Navajo's glottal stop (ʼ, a modifier
/// letter) stays part of *yáʼátʼééh*. Romanized courses are ASCII, so for them
/// this is the same as it always was.
String normalizeWord(String word) => word
    .toLowerCase()
    .replaceAll(_leadingNonLetters, '')
    .replaceAll(_trailingNonLetters, '');

final RegExp _leadingNonLetters = RegExp(
  r'^[^\p{L}\p{M}\p{N}]+',
  unicode: true,
);
final RegExp _trailingNonLetters = RegExp(
  r'[^\p{L}\p{M}\p{N}]+$',
  unicode: true,
);

/// Removes sentence punctuation from the edge of a generated draggable tile.
/// Internal apostrophes and hyphens remain part of the word.
String exerciseTokenText(String value) => value
    .replaceAll(RegExp(r'''^[\s.,!?;:…।॥،؛؟¿¡«»„"“”‘’()\[\]{}]+'''), '')
    .replaceAll(RegExp(r'''[\s.,!?;:…।॥،؛؟¿¡«»„"“”‘’()\[\]{}]+$'''), '');
