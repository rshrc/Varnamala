import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:words625/core/enums.dart';

/// Words in their own script, by their romanized spelling. Null for languages
/// without a reviewed list (`tool/word_scripts.rb`). The bundle caches it.
Future<Map<String, dynamic>>? loadWordScripts(
  AssetBundle bundle,
  TargetLanguage? language,
) => switch (language) {
  TargetLanguage.hindi ||
  TargetLanguage.nepali ||
  TargetLanguage.urdu ||
  TargetLanguage.assamese ||
  TargetLanguage.kannada ||
  TargetLanguage.tamil ||
  TargetLanguage.telugu ||
  TargetLanguage.malayalam ||
  TargetLanguage.odia ||
  // Cherokee's lessons are in phonetic spelling; the syllabary rides above.
  TargetLanguage.cherokee => bundle.loadStructuredData(
    'assets/courses/${language!.name}/word_scripts.json',
    (data) async => jsonDecode(data) as Map<String, dynamic>,
  ),
  _ => null,
};
