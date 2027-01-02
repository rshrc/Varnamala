import 'package:flutter/foundation.dart' show kDebugMode;

enum TargetLanguage {
  kannada,
  tamil,
  telugu,
  malayalam,
  hindi,
  bengali,
  odia,
  nepali,
  assamese,
  gujarati,
  marathi,
  urdu,
  sanskrit,
  spanish,
  italian,
  german,
  french,
  navajo,
  cherokee,
  quechua,
  zulu,
}

/// The BCP-47 locale a language should be *spoken* in.
///
/// Lesson text is romanized, so for a long time everything was read by an
/// Indian English voice. That is a stopgap, not a language: "akki" through an
/// English voice comes out with English vowels. Naming the real locale lets
/// [SpeechService] reach for a native voice first and fall back only when the
/// device has not got one.
extension TargetLanguageSpeech on TargetLanguage {
  String get speechLocale => switch (this) {
    TargetLanguage.kannada => 'kn-IN',
    TargetLanguage.tamil => 'ta-IN',
    TargetLanguage.telugu => 'te-IN',
    TargetLanguage.malayalam => 'ml-IN',
    TargetLanguage.hindi => 'hi-IN',
    TargetLanguage.bengali => 'bn-IN',
    TargetLanguage.odia => 'or-IN',
    TargetLanguage.nepali => 'ne-NP',
    TargetLanguage.assamese => 'as-IN',
    TargetLanguage.gujarati => 'gu-IN',
    TargetLanguage.marathi => 'mr-IN',
    TargetLanguage.urdu => 'ur-IN',
    // Sanskrit voices barely exist. Hindi shares its script and most of
    // its sounds, so it is a far better reader than English is.
    TargetLanguage.sanskrit => 'sa-IN',
    TargetLanguage.spanish => 'es-MX',
    TargetLanguage.italian => 'it-IT',
    TargetLanguage.german => 'de-DE',
    TargetLanguage.french => 'fr-FR',
    // Starter courses are text-only pending pronunciation review.
    TargetLanguage.navajo => 'nv-US',
    TargetLanguage.cherokee => 'chr-US',
    TargetLanguage.quechua => 'qu-PE',
    TargetLanguage.zulu => 'zu-ZA',
  };

  /// Locales to try, in order, before giving up on a native voice.
  List<String> get speechLocaleFallbacks => switch (this) {
    TargetLanguage.sanskrit => const ['sa-IN', 'hi-IN'],
    // Never a neighbour's voice: a Hindi reader made Nepali and Urdu sound
    // like Hindi, and a Bengali one does the same to Assamese. Their lessons
    // are recorded, so a device without the real voice plays the recording.
    TargetLanguage.assamese => const ['as-IN'],
    TargetLanguage.nepali => const ['ne-NP', 'ne-IN'],
    TargetLanguage.urdu => const ['ur-IN', 'ur-PK'],
    TargetLanguage.odia => const ['or-IN', 'od-IN'],
    TargetLanguage.spanish => const ['es-MX', 'es-US', 'es-419', 'es-ES', 'es'],
    TargetLanguage.italian => const ['it-IT', 'it'],
    TargetLanguage.german => const ['de-DE', 'de-AT', 'de-CH', 'de'],
    TargetLanguage.french => const ['fr-FR', 'fr-BE', 'fr-CH', 'fr-CA', 'fr'],
    _ => [speechLocale],
  };

  /// Whether learners may choose it. Every language ships as soon as it has
  /// courses, reviewed or not (a decision of 2027-01-02): drafts show as a
  /// Preview through [isStarter], and `docs/review/` lists what to check.
  /// A language added to the enum before its courses exist goes false here.
  bool get isOpen => true;

  /// Shown as a Preview: drafted without a fluent speaker's review. Navajo,
  /// Quechua and Zulu have all sixteen courses; Cherokee only its four
  /// starter courses (First words, Basics, Greetings, Food).
  bool get isStarter => switch (this) {
    TargetLanguage.navajo ||
    TargetLanguage.cherokee ||
    TargetLanguage.quechua ||
    TargetLanguage.zulu => true,
    _ => false,
  };

  /// Local testers can select the drafts before public release.
  bool get isSelectable => isOpen || kDebugMode;

  /// Keep starter previews text-only until pronunciation is checked.
  bool get isSpoken => switch (this) {
    // No speech model reads Cherokee at all, ElevenLabs' included.
    TargetLanguage.cherokee ||
    TargetLanguage.navajo ||
    TargetLanguage.quechua ||
    TargetLanguage.zulu => false,
    _ => true,
  };

  /// Whether the language has one standard spelling, as Spanish or German
  /// do, rather than being written in a romanization people improvise.
  ///
  /// A romanized answer is judged on its sound, so *dhanyavaad* and
  /// *danyavad* are one word. A standard spelling is judged on its letters:
  /// *pero* (but) and *perro* (dog) are different words, and a missing
  /// accent is a slip worth pointing out, not a different answer.
  bool get hasStandardSpelling => switch (this) {
    TargetLanguage.spanish ||
    TargetLanguage.italian ||
    TargetLanguage.german ||
    TargetLanguage.french ||
    TargetLanguage.navajo ||
    TargetLanguage.quechua ||
    TargetLanguage.zulu => true,
    _ => false,
  };
}

/// The [TargetLanguage] for a stored language name, or null when it is absent
/// or unrecognised - content predating the field, or a name we no longer ship.
TargetLanguage? targetLanguageNamed(String? name) {
  if (name == null) return null;
  for (final language in TargetLanguage.values) {
    if (language.name == name) return language;
  }
  return null;
}
