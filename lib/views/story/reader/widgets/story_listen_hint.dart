import 'package:flutter/material.dart';
import 'package:words625/views/widgets/maya.dart';

/// Shown in place of the lines while the words are hidden.
class StoryListenHint extends StatelessWidget {
  const StoryListenHint({super.key});

  @override
  Widget build(BuildContext context) => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          const Maya('glasses', size: 110),
          const SizedBox(height: 12),
          Text(
            'Just listen and watch',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          Text(
            'Can you tell what is happening?',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    ),
  );
}
