// Dart imports:
import 'dart:io';

// Package imports:
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:words625/core/enums.dart';
import 'package:words625/core/upcoming_language.dart';

void main() {
  test('every coming-soon language has an emblem', () {
    for (final language in upcomingLanguages) {
      expect(
        File(language.emblem).existsSync(),
        isTrue,
        reason: '${language.emblem} is missing',
      );
    }
  });

  test('a coming-soon language is not also an open one', () {
    final open = TargetLanguage.values.map((language) => language.name);
    for (final language in upcomingLanguages) {
      expect(open, isNot(contains(language.id)));
    }
  });

  test('coming-soon languages are listed A to Z, once each', () {
    final names = upcomingLanguages.map((l) => l.englishName).toList();
    expect(names, [...names]..sort());
    expect(names.toSet(), hasLength(names.length));
  });
}
