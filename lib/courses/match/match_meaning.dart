/// A dictionary gloss cut down to fit a Match Madness tile, or null when it
/// will not go.
///
/// Qualifiers come off the end ("dosa (food)" is "dosa"), and of several
/// meanings the first is kept ("then, at that time" is "then"). A gloss that
/// is a grammar note ("to (dative suffix)") or has its qualifier in the middle
/// ("does (he) go?") is not a meaning on its own, and what is left has to read
/// at a glance: three words at most.
String? matchMeaning(String gloss) {
  if (_grammarNote.hasMatch(gloss) || _qualifierInside.hasMatch(gloss)) {
    return null;
  }
  final plain = gloss.replaceAll(RegExp(r'\s*\([^)]*\)'), ' ').trim();
  final meaning = plain.split(RegExp(r'\s*[/;,]\s*')).first.trim();
  if (meaning.isEmpty || meaning.contains('(') || meaning.contains(')')) {
    return null;
  }
  if (meaning.length > 22 || meaning.split(RegExp(r'\s+')).length > 3) {
    return null;
  }
  return meaning;
}

final RegExp _grammarNote = RegExp(
  r'\([^)]*\b(suffix|marker|particle|case|postposition|plural|tense|honorific)\b',
  caseSensitive: false,
);

final RegExp _qualifierInside = RegExp(r'\S\s*\([^)]*\)\s*[^\s,;/]');
