import 'package:flutter/material.dart';
import 'package:words625/views/theme.dart';

/// Colours the foot of a lesson once an answer is checked, so the verdict
/// reads as its own place and not as text over the last answer.
class VerdictBand extends StatelessWidget {
  const VerdictBand({required this.correct, required this.child, super.key});

  /// Null while the learner is still answering.
  final bool? correct;
  final Widget child;

  @override
  Widget build(BuildContext context) => AnimatedContainer(
    duration: MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 190),
    decoration: BoxDecoration(
      color: switch (correct) {
        null => Theme.of(context).scaffoldBackgroundColor,
        true => context.appTint(context.appSuccess, .16),
        false => context.appTint(context.appDanger, .13),
      },
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(correct == null ? 0 : AppRadius.xLarge),
      ),
    ),
    child: child,
  );
}
