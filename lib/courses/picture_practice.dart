import 'package:flutter/services.dart';
import 'package:yaml/yaml.dart';

import 'package:words625/core/enums.dart';
import 'package:words625/courses/concept_catalogue.dart';
import 'package:words625/domain/course/course.dart';

/// These course identities are independent of the sentence courses and their
/// legacy preference keys. They never participate in path unlocking.
enum PicturePractice {
  colours('Colours in pictures', ['colours']),
  numbers('Numbers in pictures', [
    'counting',
    'teens',
    'tens',
    'shopping',
    'quantities',
  ]);

  const PicturePractice(this.title, this.groups);
  final String title;
  final List<String> groups;

  String get id => 'picture_$name';

  /// Whether [language] has a row in every group of pictures.yaml. Cherokee
  /// does not yet: its colours and larger numbers wait on a fluent speaker,
  /// and a half-filled board would teach guesses.
  static bool offeredIn(TargetLanguage language) =>
      language != TargetLanguage.cherokee;

  static Map<String, Concept>? conceptsFor(Course course, Level level) {
    if (!values.any((module) => module.id == course.courseId)) return null;
    return {
      for (final word in level.words!)
        word.concept: Concept(id: word.concept, label: word.gloss!),
    };
  }

  Future<Course> load(TargetLanguage language, {AssetBundle? bundle}) async {
    final data = await (bundle ?? rootBundle).loadStructuredData<YamlMap>(
      'assets/courses/pictures.yaml',
      (source) async => loadYaml(source) as YamlMap,
    );
    final levels = <Level>[];
    for (final group in groups) {
      final row = data[group] as YamlMap;
      final keys = row['keys'] as YamlList;
      final words = (row[language.name] as YamlList).cast<String>();
      if (keys.length != words.length || words.toSet().length != keys.length) {
        throw FormatException('Check $group for ${language.name}');
      }
      levels.add(
        Level(
          level: levels.length + 1,
          words: [
            for (final (index, key) in keys.indexed)
              VocabularyWord(
                concept: 'practice/${key.toString().replaceAll(' ', '_')}',
                word: words[index],
                gloss: _label(key, language),
              ),
          ],
        ),
      );
    }
    return Course(
      courseName: title,
      courseId: id,
      language: language.name,
      levels: levels,
    );
  }

  static String _label(Object? key, TargetLanguage language) {
    if (key is! int) return key.toString();
    final zero = switch (language) {
      TargetLanguage.hindi ||
      TargetLanguage.marathi ||
      TargetLanguage.nepali ||
      TargetLanguage.sanskrit => '०',
      TargetLanguage.assamese || TargetLanguage.bengali => '০',
      TargetLanguage.gujarati => '૦',
      TargetLanguage.kannada => '೦',
      TargetLanguage.malayalam => '൦',
      TargetLanguage.odia => '୦',
      TargetLanguage.tamil => '௦',
      TargetLanguage.telugu => '౦',
      TargetLanguage.urdu => '۰',
      _ => null,
    };
    if (zero == null) return '$key';
    final local = String.fromCharCodes(
      key.toString().codeUnits.map((digit) => digit - 48 + zero.codeUnitAt(0)),
    );
    return '$key · $local';
  }
}
