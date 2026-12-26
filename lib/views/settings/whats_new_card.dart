// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import 'package:words625/domain/changelog/changelog_entry.dart';
import 'package:words625/service/changelog.dart';
import 'package:words625/views/theme.dart';

/// The short changelog: the latest release open, older ones a tap away.
class WhatsNewCard extends StatefulWidget {
  const WhatsNewCard({super.key, this.entries});

  /// Supplied by tests; otherwise read from [changelogAsset].
  final Future<List<ChangelogEntry>>? entries;

  @override
  State<WhatsNewCard> createState() => _WhatsNewCardState();
}

class _WhatsNewCardState extends State<WhatsNewCard> {
  // Loaded once: a future built in build() would reload on every rebuild.
  late final Future<List<ChangelogEntry>> _entries =
      widget.entries ?? loadChangelog();
  bool _showAll = false;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
        child: FutureBuilder<List<ChangelogEntry>>(
          future: _entries,
          builder: (context, snapshot) {
            final entries = snapshot.data ?? const <ChangelogEntry>[];
            final shown = _showAll ? entries : entries.take(1);
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'What’s new',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                if (snapshot.hasError)
                  const Padding(
                    padding: EdgeInsets.only(top: 12, bottom: 6),
                    child: Text('The changelog could not be loaded.'),
                  ),
                for (final entry in shown) _Release(entry: entry),
                if (entries.length > 1)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      onPressed: () => setState(() => _showAll = !_showAll),
                      icon: Icon(
                        _showAll
                            ? Icons.expand_less_rounded
                            : Icons.expand_more_rounded,
                      ),
                      label: Text(
                        _showAll
                            ? 'Show less'
                            : 'Earlier releases (${entries.length - 1})',
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _Release extends StatelessWidget {
  const _Release({required this.entry});

  final ChangelogEntry entry;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final version = entry.version;
    return Padding(
      padding: const EdgeInsets.only(top: 14, bottom: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            version == null ? entry.date : '${entry.date} · v$version',
            style: text.labelMedium?.copyWith(
              color: context.appTextSecondary,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.4,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            entry.title,
            style: text.titleSmall?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 6),
          for (final change in entry.changes)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(2, 1, 8, 0),
                    child: Text(
                      '•',
                      style: text.bodyMedium?.copyWith(
                        color: context.appAccent,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  Expanded(child: Text(change, style: text.bodyMedium)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
