import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:words625/core/enums.dart';

/// Words in their own script, by their romanized spelling. Null for languages
/// without a reviewed list (`tool/word_scripts.rb`). The bundle caches it.
Future<Map<String, dynamic>>? loadWordScripts(
  AssetBundle bundle,
  TargetLanguage? language,
) => switch (language) {
  TargetLanguage.kannada ||
  TargetLanguage.tamil ||
  TargetLanguage.telugu ||
  TargetLanguage.malayalam ||
  TargetLanguage.odia => bundle.loadStructuredData(
    'assets/courses/${language!.name}/word_scripts.json',
    (data) async => jsonDecode(data) as Map<String, dynamic>,
  ),
  _ => null,
};
