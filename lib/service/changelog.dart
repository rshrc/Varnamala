// Flutter imports:
import 'package:flutter/services.dart';

// Package imports:
import 'package:yaml/yaml.dart';

// Project imports:
import 'package:words625/domain/changelog/changelog_entry.dart';

const String changelogAsset = 'assets/changelog.yaml';

/// Reads the bundled changelog, newest release first.
Future<List<ChangelogEntry>> loadChangelog([AssetBundle? bundle]) async {
  final text = await (bundle ?? rootBundle).loadString(changelogAsset);
  return parseChangelog(text);
}

/// Parses the YAML list in [changelogAsset]. Kept apart from loading so tests
/// can feed it text directly.
List<ChangelogEntry> parseChangelog(String text) {
  final releases = loadYaml(text) as YamlList? ?? YamlList();
  return [
    for (final release in releases.cast<YamlMap>())
      ChangelogEntry(
        version: release['version']?.toString(),
        date: release['date'].toString(),
        title: release['title'].toString(),
        changes: [
          for (final change in release['changes'] as YamlList)
            change.toString(),
        ],
      ),
  ];
}
