import 'package:countup/countup.dart';
import 'package:flutter/material.dart';
import 'package:words625/core/shared_latest.dart';
import 'package:words625/views/widgets/loader.dart';
import 'package:words625/views/widgets/stat_art.dart';

/// A live total beside its drawing, for an app bar.
///
/// Draws the last known total in its first frame and counts only the change:
/// from 1,240 to 1,270 when XP is earned, never up from zero. It used to
/// count up from zero, after a spinner, every time the app bar was rebuilt.
class StatCount extends StatefulWidget {
  const StatCount(
    this.art, {
    required this.tooltip,
    required this.source,
    super.key,
  });

  final StatArt art;
  final String tooltip;

  /// The total, shared and kept by its provider (`GameProvider.score`).
  final SharedLatest<int> source;

  @override
  State<StatCount> createState() => _StatCountState();
}

class _StatCountState extends State<StatCount> {
  /// What was on screen before the latest total arrived: where the count
  /// starts from.
  late int? _shown = widget.source.latest;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: widget.tooltip,
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        widget.art.icon(size: 28),
        const SizedBox(width: 4),
        StreamBuilder<int>(
          initialData: widget.source.latest,
          stream: widget.source.stream,
          builder: (context, snapshot) {
            final total = snapshot.data;
            if (total == null) return const Loader();
            final from = _shown ?? total;
            _shown = total;
            return Countup(
              // A new key per change, so Countup runs from the old total to
              // the new one rather than resuming a finished animation.
              key: ValueKey(total),
              begin: from.toDouble(),
              end: total.toDouble(),
              duration: from == total
                  ? Duration.zero
                  : const Duration(milliseconds: 600),
              separator: ',',
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w900),
            );
          },
        ),
      ],
    ),
  );
}
