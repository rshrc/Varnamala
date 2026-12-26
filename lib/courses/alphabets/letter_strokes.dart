// Flutter imports:
import 'package:flutter/services.dart';

// Package imports:
import 'package:yaml/yaml.dart';

/// The folder of handwriting paths: one YAML file per script, each letter a
/// list of strokes in the order they are written.
const String letterStrokesFolder = 'assets/alphabets/strokes/';

/// How each letter is written, for the tracing pad.
///
/// Letters from different scripts never share a code point, so one table
/// keyed by the letter covers every language, and a new script is a new file
/// in [letterStrokesFolder] with no code to change.
class LetterStrokes {
  LetterStrokes._();

  static final LetterStrokes instance = LetterStrokes._();

  Map<String, List<String>>? _all;
  Future<Map<String, List<String>>>? _loading;

  /// The strokes of [letter], already loaded; null until [load] has finished.
  /// Empty when no file describes the letter.
  List<String>? loaded(String letter) =>
      _all == null ? null : _all![letter] ?? const [];

  /// The strokes of [letter], loading every script's file the first time.
  Future<List<String>> of(String letter) async =>
      (await load())[letter] ?? const [];

  Future<Map<String, List<String>>> load([AssetBundle? bundle]) =>
      _loading ??= _read(bundle ?? rootBundle).then((all) => _all = all);

  static Future<Map<String, List<String>>> _read(AssetBundle bundle) async {
    final manifest = await AssetManifest.loadFromAssetBundle(bundle);
    final files = manifest.listAssets().where(
      (path) => path.startsWith(letterStrokesFolder) && path.endsWith('.yaml'),
    );
    final all = <String, List<String>>{};
    for (final file in files) {
      all.addAll(parseLetterStrokes(await bundle.loadString(file)));
    }
    return all;
  }
}

/// One script's file: `letter: [stroke, stroke, ...]`.
Map<String, List<String>> parseLetterStrokes(String source) {
  final document = loadYaml(source);
  if (document is! YamlMap) return const {};
  return {
    for (final MapEntry(:key, :value) in document.entries)
      key.toString(): [for (final stroke in value as YamlList) '$stroke'],
  };
}
