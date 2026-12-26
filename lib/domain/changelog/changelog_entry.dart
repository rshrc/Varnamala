import 'package:freezed_annotation/freezed_annotation.dart';

part 'changelog_entry.freezed.dart';

/// One release in `assets/changelog.yaml`, as learners read it.
@freezed
abstract class ChangelogEntry with _$ChangelogEntry {
  const factory ChangelogEntry({
    /// Absent for work that is live but not yet tagged as a release.
    String? version,

    /// A month and year, written for people: "December 2026".
    required String date,
    required String title,
    required List<String> changes,
  }) = _ChangelogEntry;
}
