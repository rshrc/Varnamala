import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:words625/domain/changelog/changelog_entry.dart';
import 'package:words625/service/changelog.dart';
import 'package:words625/views/settings/whats_new_card.dart';

void main() {
  test('the bundled changelog parses, and every release says something', () {
    final entries = parseChangelog(File(changelogAsset).readAsStringSync());
    expect(entries, isNotEmpty);
    for (final entry in entries) {
      expect(entry.title.trim(), isNotEmpty);
      expect(entry.date.trim(), isNotEmpty);
      expect(entry.changes, isNotEmpty, reason: entry.title);
    }
  });

  test('the version is optional', () {
    final entries = parseChangelog('''
- date: January 2027
  title: Untagged
  changes: [One thing]
- version: 1.0.0
  date: December 2026
  title: Tagged
  changes: [Another]
''');
    expect(entries.first.version, isNull);
    expect(entries.last.version, '1.0.0');
  });

  testWidgets('shows the latest release, and older ones on request', (
    tester,
  ) async {
    const entries = [
      ChangelogEntry(date: 'Now', title: 'Latest', changes: ['New thing']),
      ChangelogEntry(
        version: '0.1.0',
        date: 'Before',
        title: 'Older',
        changes: ['Old thing'],
      ),
    ];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: WhatsNewCard(entries: Future.value(entries)),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('New thing'), findsOneWidget);
    expect(find.text('Old thing'), findsNothing);

    await tester.tap(find.text('Earlier releases (1)'));
    await tester.pumpAndSettle();
    expect(find.text('Old thing'), findsOneWidget);
    expect(find.text('Before · v0.1.0'), findsOneWidget);
  });
}
