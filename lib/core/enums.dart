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
  navajo,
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
    TargetLanguage.urdu => 'ur-PK',
    // Sanskrit voices barely exist. Hindi shares its script and most of
    // its sounds, so it is a far better reader than English is.
    TargetLanguage.sanskrit => 'sa-IN',
    TargetLanguage.spanish => 'es-MX',
    TargetLanguage.italian => 'it-IT',
    TargetLanguage.german => 'de-DE',
    // Starter courses are text-only pending pronunciation review.
    TargetLanguage.navajo => 'nv-US',
    TargetLanguage.quechua => 'qu-PE',
    TargetLanguage.zulu => 'zu-ZA',
  };

  /// Locales to try, in order, before giving up on a native voice.
  List<String> get speechLocaleFallbacks => switch (this) {
    TargetLanguage.sanskrit => const ['sa-IN', 'hi-IN'],
    TargetLanguage.assamese => const ['as-IN', 'bn-IN'],
    TargetLanguage.nepali => const ['ne-NP', 'ne-IN', 'hi-IN'],
    TargetLanguage.urdu => const ['ur-PK', 'ur-IN', 'hi-IN'],
    TargetLanguage.odia => const ['or-IN', 'od-IN'],
    TargetLanguage.spanish => const ['es-MX', 'es-US', 'es-419', 'es-ES', 'es'],
    TargetLanguage.italian => const ['it-IT', 'it'],
    TargetLanguage.german => const ['de-DE', 'de-AT', 'de-CH', 'de'],
    _ => [speechLocale],
  };

  /// Whether its courses are written, so learners may choose it. A language
  /// whose content is still being authored keeps its place in the enum, and
  /// the picker shows it under Coming soon until this turns true.
  bool get isOpen => switch (this) {
    // Drafts awaiting a native speaker's review: see docs/review/.
    TargetLanguage.navajo ||
    TargetLanguage.quechua ||
    TargetLanguage.zulu => false,
    _ => true,
  };

  /// Local testers can select the drafts before public release.
  bool get isSelectable => isOpen || kDebugMode;

  /// Keep starter previews text-only until pronunciation is checked.
  bool get isSpoken => switch (this) {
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
