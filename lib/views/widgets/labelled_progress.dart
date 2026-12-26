import 'package:flutter/material.dart';

/// A progress bar with "35 / 100" beside it.
class LabelledProgress extends StatelessWidget {
  const LabelledProgress({
    required this.done,
    required this.total,
    required this.accent,
    super.key,
  });

  final int done;
  final int total;
  final Color accent;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: LinearProgressIndicator(
          value: total > 0 ? (done / total).clamp(0.0, 1.0) : 0,
          minHeight: 10,
          color: accent,
        ),
      ),
      const SizedBox(width: 10),
      Text('$done / $total', style: Theme.of(context).textTheme.labelMedium),
    ],
  );
}
