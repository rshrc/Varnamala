// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import 'package:words625/views/theme.dart';

/// The heading over the coming-soon languages in the picker.
class UpcomingLanguagesHeader extends StatelessWidget {
  const UpcomingLanguagesHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 28, 4, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Coming soon',
            style: text.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 4),
          Text(
            'Built with the people who speak them. Tap one to help.',
            style: text.bodyMedium?.copyWith(color: context.appTextSecondary),
          ),
        ],
      ),
    );
  }
}
