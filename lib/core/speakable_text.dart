/// [text] as a device voice should be given it: punctuation that a person
/// would perform rather than say is turned into the pause it stands for.
///
/// Device voices read some marks aloud, "dot dot dot" for a trailing-off
/// `...`, and the exact behaviour differs by language and engine. Recordings
/// never need this: ElevenLabs performs the marks. The device voice is the
/// fallback when a recording is missing or fails to load, and is the only
/// voice a learner hears on an unrecorded line.
String speakableText(String text) => text
    // A trailing-off or a hesitation is a pause: a comma mid-line, nothing
    // at the end.
    .replaceAll(RegExp(r'\s*(\.{2,}|…)\s*$'), '')
    .replaceAll(RegExp(r'\s*(\.{2,}|…)\s*'), ', ')
    // "?!" and "!!!" are one question or one exclamation, said once.
    .replaceAll(RegExp(r'[?!]*\?[?!]*'), '?')
    .replaceAll(RegExp(r'!{2,}'), '!')
    // Dashes standing between words, quotation marks, and brackets are
    // layout, not speech.
    .replaceAll(RegExp(r'\s+[-–—]+\s+'), ', ')
    .replaceAll(RegExp('["“”‘’()]'), '')
    .replaceAll(RegExp(r'\s{2,}'), ' ')
    .trim();
