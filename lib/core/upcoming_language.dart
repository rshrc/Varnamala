import 'package:words625/core/language_region.dart';

/// A language the picker shows as coming soon: named and drawn, but with no
/// course yet, so it cannot be chosen.
///
/// Kept apart from [TargetLanguage] on purpose. A value there is a language
/// with courses, a league board and a voice; adding one before its content
/// exists would put empty boards and missing-course fallbacks in front of
/// learners.
class UpcomingLanguage {
  const UpcomingLanguage({
    required this.id,
    required this.englishName,
    required this.nativeName,
    required this.region,
    required this.group,
  });

  /// The name it will take in [TargetLanguage] and `assets/courses/` when it
  /// ships; also its emblem's file name.
  final String id;
  final String englishName;
  final String nativeName;
  final String region;
  final LanguageRegion group;

  String get emblem => 'assets/emblems/$id.svg';
}

/// The next languages, A to Z. Each needs a native speaker to review its
/// courses before it opens. None of the Native American languages has a voice
/// on ElevenLabs, so they will start as text-only lessons.
const List<UpcomingLanguage> upcomingLanguages = [
  UpcomingLanguage(
    id: 'amharic',
    group: LanguageRegion.africa,
    englishName: 'Amharic',
    nativeName: 'አማርኛ',
    region: 'Ethiopia',
  ),
  UpcomingLanguage(
    id: 'basque',
    group: LanguageRegion.europe,
    englishName: 'Basque',
    nativeName: 'Euskara',
    region: 'Basque Country',
  ),
  UpcomingLanguage(
    id: 'cherokee',
    group: LanguageRegion.americas,
    englishName: 'Cherokee',
    nativeName: 'ᏣᎳᎩ',
    region: 'Oklahoma & Carolina',
  ),
  UpcomingLanguage(
    id: 'irish',
    group: LanguageRegion.europe,
    englishName: 'Irish',
    nativeName: 'Gaeilge',
    region: 'Ireland',
  ),
  UpcomingLanguage(
    id: 'maori',
    group: LanguageRegion.oceania,
    englishName: 'Māori',
    nativeName: 'Te reo Māori',
    region: 'Aotearoa',
  ),
  UpcomingLanguage(
    id: 'swahili',
    group: LanguageRegion.africa,
    englishName: 'Swahili',
    nativeName: 'Kiswahili',
    region: 'East Africa',
  ),
  UpcomingLanguage(
    id: 'welsh',
    group: LanguageRegion.europe,
    englishName: 'Welsh',
    nativeName: 'Cymraeg',
    region: 'Wales',
  ),
  UpcomingLanguage(
    id: 'yoruba',
    group: LanguageRegion.africa,
    englishName: 'Yoruba',
    nativeName: 'Èdè Yorùbá',
    region: 'West Africa',
  ),
];
