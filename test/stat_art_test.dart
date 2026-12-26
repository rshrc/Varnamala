import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:words625/core/language_info.dart';
import 'package:words625/views/home/components/home_destinations.dart';
import 'package:words625/views/leaderboard/components/podium.dart';
import 'package:words625/views/widgets/stat_art.dart';

/// These paths are built from names, so a renamed value or file would only
/// show up as a blank space on screen.
void main() {
  test('every drawing named in code has its file', () {
    final paths = [
      for (final art in StatArt.values) 'assets/images/stat_${art.name}.svg',
      for (final place in Podium.values)
        'assets/images/medal_${place.name}.svg',
      for (final tab in HomeDestination.values) tab.asset,
      'assets/images/nav_script.svg',
      for (final info in supportedLanguages) info.emblem,
      'assets/images/crown.svg',
    ];
    for (final path in paths) {
      expect(File(path).existsSync(), isTrue, reason: path);
    }
  });
}
