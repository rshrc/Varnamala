import 'package:words625/core/enums.dart';
import 'package:words625/courses/story/story_catalogue.dart';

/// Which languages the stories are told in, and how a telling's language code maps
/// to the app's. The only place a BCP-47 code is tied to a [TargetLanguage];
/// nothing else in the stories' code names a language.
abstract final class StoryLanguages {
  /// Telling codes to the app's languages.
  static const byCode = <String, TargetLanguage>{
    'as': TargetLanguage.assamese,
    'bn': TargetLanguage.bengali,
    'de': TargetLanguage.german,
    'es': TargetLanguage.spanish,
    'fr': TargetLanguage.french,
    'gu': TargetLanguage.gujarati,
    'hi': TargetLanguage.hindi,
    'it': TargetLanguage.italian,
    'kn': TargetLanguage.kannada,
    'ml': TargetLanguage.malayalam,
    'mr': TargetLanguage.marathi,
    'ne': TargetLanguage.nepali,
    'or': TargetLanguage.odia,
    'sa': TargetLanguage.sanskrit,
    'ta': TargetLanguage.tamil,
    'te': TargetLanguage.telugu,
    'ur': TargetLanguage.urdu,
  };

  /// Tellings that are written but not offered to learners yet, because
  /// lines in them have no recording, and most browsers have no device voice
  /// to fall back on. Put a code here while its scenes are being recorded, and
  /// take it out once they are pushed. Empty: Assamese, Nepali, Urdu,
  /// Spanish, German and Italian were recorded and pushed on 2027-01-01.
  ///
  /// They stay in [StoryCatalogue], so their episodes are still built and
  /// tested. To read one locally:
  /// `flutter run -d chrome --dart-define=STORY_PREVIEW=<code>`.
  static const heldBack = <String>{};

  static const _preview = String.fromEnvironment('STORY_PREVIEW');

  /// The languages learners are offered stories in, series by series.
  static final toldIn = [
    for (final series in StoryCatalogue.all)
      for (final code in series.tellings)
        if (!heldBack.contains(code) || _preview.split(',').contains(code))
          code,
  ];

  /// The telling code for [language], if a story is told in it yet.
  static String? tellingFor(TargetLanguage language) =>
      toldIn.where((code) => byCode[code] == language).firstOrNull;
}
