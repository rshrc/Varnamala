// Project imports:
import 'package:words625/core/enums.dart';
import 'package:words625/core/language_region.dart';

/// Everything the UI needs to present a language in one place: how to name it,
/// how it writes itself, where it lives, and the emblem on its card.
///
/// The picker and the home app bar both read from here, so a new language is
/// added once rather than in every widget that happens to show a flag.
class LanguageInfo {
  const LanguageInfo({
    required this.language,
    required this.englishName,
    required this.nativeName,
    required this.region,
    required this.group,
  });

  final TargetLanguage language;
  final String englishName;

  /// The language's name in its own script.
  final String nativeName;

  /// Where it is spoken — the subtitle on the card.
  final String region;
  final LanguageRegion group;

  /// A letter of the language's own script on a tile. The letters are outlines
  /// from the Baloo 2 family (SIL Open Font License), so they need no font.
  String get emblem => 'assets/emblems/${language.name}.svg';
}

/// Every language the app teaches, in alphabetical order — the order the
/// picker shows them in.
const List<LanguageInfo> supportedLanguages = [
  LanguageInfo(
    language: TargetLanguage.assamese,
    group: LanguageRegion.southAsia,
    englishName: 'Assamese',
    nativeName: 'অসমীয়া',
    region: 'Assam',
  ),
  LanguageInfo(
    language: TargetLanguage.bengali,
    group: LanguageRegion.southAsia,
    englishName: 'Bengali',
    nativeName: 'বাংলা',
    region: 'West Bengal',
  ),
  LanguageInfo(
    language: TargetLanguage.french,
    group: LanguageRegion.europe,
    englishName: 'French',
    nativeName: 'Français',
    region: 'France & beyond',
  ),
  LanguageInfo(
    language: TargetLanguage.german,
    group: LanguageRegion.europe,
    englishName: 'German',
    nativeName: 'Deutsch',
    region: 'Germany & Austria',
  ),
  LanguageInfo(
    language: TargetLanguage.cherokee,
    group: LanguageRegion.americas,
    englishName: 'Cherokee',
    nativeName: 'ᏣᎳᎩ',
    region: 'Oklahoma & Carolina',
  ),
  LanguageInfo(
    language: TargetLanguage.gujarati,
    group: LanguageRegion.southAsia,
    englishName: 'Gujarati',
    nativeName: 'ગુજરાતી',
    region: 'Gujarat',
  ),
  LanguageInfo(
    language: TargetLanguage.hindi,
    group: LanguageRegion.southAsia,
    englishName: 'Hindi',
    nativeName: 'हिन्दी',
    region: 'North India',
  ),
  LanguageInfo(
    language: TargetLanguage.italian,
    group: LanguageRegion.europe,
    englishName: 'Italian',
    nativeName: 'Italiano',
    region: 'Italy',
  ),
  LanguageInfo(
    language: TargetLanguage.kannada,
    group: LanguageRegion.southAsia,
    englishName: 'Kannada',
    nativeName: 'ಕನ್ನಡ',
    region: 'Karnataka',
  ),
  LanguageInfo(
    language: TargetLanguage.malayalam,
    group: LanguageRegion.southAsia,
    englishName: 'Malayalam',
    nativeName: 'മലയാളം',
    region: 'Kerala',
  ),
  LanguageInfo(
    language: TargetLanguage.marathi,
    group: LanguageRegion.southAsia,
    englishName: 'Marathi',
    nativeName: 'मराठी',
    region: 'Maharashtra',
  ),
  LanguageInfo(
    language: TargetLanguage.navajo,
    group: LanguageRegion.americas,
    englishName: 'Navajo',
    nativeName: 'Diné bizaad',
    region: 'Navajo Nation',
  ),
  LanguageInfo(
    language: TargetLanguage.nepali,
    group: LanguageRegion.southAsia,
    englishName: 'Nepali',
    nativeName: 'नेपाली',
    region: 'Nepal',
  ),
  LanguageInfo(
    language: TargetLanguage.odia,
    group: LanguageRegion.southAsia,
    englishName: 'Odia',
    nativeName: 'ଓଡ଼ିଆ',
    region: 'Odisha',
  ),
  LanguageInfo(
    language: TargetLanguage.quechua,
    group: LanguageRegion.americas,
    englishName: 'Quechua',
    nativeName: 'Runasimi',
    region: 'The Andes',
  ),
  LanguageInfo(
    language: TargetLanguage.sanskrit,
    group: LanguageRegion.southAsia,
    englishName: 'Sanskrit',
    nativeName: 'संस्कृतम्',
    region: 'Classical',
  ),
  LanguageInfo(
    language: TargetLanguage.spanish,
    group: LanguageRegion.europe,
    englishName: 'Spanish',
    nativeName: 'Español',
    region: 'Spain & Latin America',
  ),
  LanguageInfo(
    language: TargetLanguage.tamil,
    group: LanguageRegion.southAsia,
    englishName: 'Tamil',
    nativeName: 'தமிழ்',
    region: 'Tamil Nadu',
  ),
  LanguageInfo(
    language: TargetLanguage.telugu,
    group: LanguageRegion.southAsia,
    englishName: 'Telugu',
    nativeName: 'తెలుగు',
    region: 'Andhra & Telangana',
  ),
  LanguageInfo(
    language: TargetLanguage.urdu,
    group: LanguageRegion.southAsia,
    englishName: 'Urdu',
    nativeName: 'اردو',
    region: 'South Asia',
  ),
  LanguageInfo(
    language: TargetLanguage.zulu,
    group: LanguageRegion.africa,
    englishName: 'Zulu',
    nativeName: 'isiZulu',
    region: 'Southern Africa',
  ),
];

/// The languages a learner can choose now: [supportedLanguages] whose
/// courses are written ([TargetLanguage.isOpen]).
final List<LanguageInfo> openLanguages = [
  for (final info in supportedLanguages)
    if (info.language.isOpen) info,
];

final Map<TargetLanguage, LanguageInfo> _byLanguage = {
  for (final info in supportedLanguages) info.language: info,
};

LanguageInfo languageInfo(TargetLanguage language) =>
    _byLanguage[language] ?? _byLanguage[TargetLanguage.kannada]!;

/// Looks up by the string [AppPrefs] stores, falling back to Kannada.
LanguageInfo languageInfoByName(String name) => supportedLanguages.firstWhere(
  (info) => info.language.name == name.toLowerCase(),
  orElse: () => _byLanguage[TargetLanguage.kannada]!,
);
