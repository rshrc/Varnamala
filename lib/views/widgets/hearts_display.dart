// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:provider/provider.dart';

// Project imports:
import 'package:words625/application/hearts_provider.dart';
import 'package:words625/views/widgets/loader.dart';
import 'package:words625/views/widgets/stat_art.dart';

class HeartsDisplay extends StatelessWidget {
  const HeartsDisplay({super.key});

  @override
  Widget build(BuildContext context) {
    final hearts = context.read<HeartsProvider>().hearts;
    return StreamBuilder<HeartsState>(
      initialData: hearts.latest,
      stream: hearts.stream,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting &&
            !snapshot.hasData) {
          return const Loader();
        }

        final heartsState =
            snapshot.data ??
            const HeartsState(
              hearts: HeartsProvider.maxHearts,
              heartsRefillAt: null,
            );
        final isInfinite =
            heartsState.hearts >= HeartsProvider.maxHearts &&
            heartsState.heartsRefillAt == null;

        return Tooltip(
          message: isInfinite ? 'Infinite Hearts' : 'Hearts',
          triggerMode: TooltipTriggerMode.tap,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              StatArt.heart.icon(size: 28),
              const SizedBox(width: 6),
              if (isInfinite)
                const Icon(Icons.all_inclusive_rounded, size: 20)
              else
                Text(
                  '${heartsState.hearts}',
                  style: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w900),
                ),
            ],
          ),
        );
      },
    );
  }
}
