// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import 'package:words625/core/external_links.dart';
import 'package:words625/views/theme.dart';
import 'package:words625/views/widgets/beta_badge.dart';

/// Where the code lives, and how to tell us something is broken.
class OpenSourceCard extends StatelessWidget {
  const OpenSourceCard({super.key});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 19),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text('Open source', style: text.titleMedium),
                const SizedBox(width: 8),
                const BetaBadge(compact: true),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'Varnamala is free, open source, and in very early beta, so '
              'some things will break. Read the code, tell us what went '
              'wrong, or send a fix.',
              style: text.bodyMedium?.copyWith(color: context.appTextSecondary),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                FilledButton.tonalIcon(
                  onPressed: () => launchExternalLink(
                    context,
                    repositoryUri,
                    source: 'settings_github',
                  ),
                  icon: const Icon(Icons.code_rounded),
                  label: const Text('View on GitHub'),
                ),
                OutlinedButton.icon(
                  onPressed: () => launchExternalLink(
                    context,
                    newIssueUri,
                    source: 'settings_issue',
                  ),
                  icon: const Icon(Icons.bug_report_outlined),
                  label: const Text('Report a problem'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
