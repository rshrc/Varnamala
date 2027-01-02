// Dart imports:
import 'dart:convert';

// Project imports:
import 'package:words625/core/enums.dart';
import 'package:words625/di/injection.dart';
import 'package:words625/domain/match/word_memory.dart';
import 'package:words625/service/locator.dart';

/// Match Madness's memory for one language: every word's [WordMemory], how
/// many runs there have been, and the best score.
///
/// Kept on the device, one preference per language
/// (`matchMemory.v1.<language>`), and written once a run ends rather than on
/// every tap.
class MatchMemory {
  MatchMemory._(this.language, this._words, this.runs, this.bestScore);

  factory MatchMemory.empty(TargetLanguage language) =>
      MatchMemory._(language, {}, 0, 0);

  factory MatchMemory.load(TargetLanguage language) {
    if (!getIt.isRegistered<AppPrefs>()) return MatchMemory.empty(language);
    final stored = getIt<AppPrefs>().preferences
        .getString(_key(language), defaultValue: '')
        .getValue();
    if (stored.isEmpty) return MatchMemory.empty(language);
    try {
      final json = jsonDecode(stored) as Map<String, dynamic>;
      final words = (json['words'] as Map? ?? const {}).map(
        (word, memory) => MapEntry(
          word as String,
          WordMemory.fromJson((memory as Map).cast<String, dynamic>()),
        ),
      );
      return MatchMemory._(
        language,
        words,
        json['runs'] as int? ?? 0,
        json['best'] as int? ?? 0,
      );
    } on Object {
      // A preference from a build that wrote something else: start over
      // rather than refuse to play.
      return MatchMemory.empty(language);
    }
  }

  static String _key(TargetLanguage language) =>
      'matchMemory.v1.${language.name}';

  final TargetLanguage language;
  final Map<String, WordMemory> _words;
  int runs;
  int bestScore;

  WordMemory of(String word) => _words[word] ?? const WordMemory();

  void put(String word, WordMemory memory) => _words[word] = memory;

  Future<void> save() async {
    if (!getIt.isRegistered<AppPrefs>()) return;
    await getIt<AppPrefs>().preferences.setString(
      _key(language),
      jsonEncode({
        'runs': runs,
        'best': bestScore,
        'words': {
          for (final entry in _words.entries) entry.key: entry.value.toJson(),
        },
      }),
    );
  }
}
