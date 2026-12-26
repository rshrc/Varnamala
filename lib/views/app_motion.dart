import 'package:flutter/widgets.dart';
import 'package:flutter_animate/flutter_animate.dart';

/// One-shot transitions. Use a key only when a new event should replay a cue.
extension AppMotion on Widget {
  Widget arrive(BuildContext context, {Key? key, int delayMs = 0}) {
    if (MediaQuery.disableAnimationsOf(context)) return this;
    return animate(key: key)
        .fade(
          begin: .55,
          end: 1,
          delay: delayMs.ms,
          duration: 180.ms,
          curve: Curves.easeOut,
        )
        .moveY(
          begin: 7,
          end: 0,
          delay: delayMs.ms,
          duration: 240.ms,
          curve: Curves.easeOutCubic,
        );
  }

  Widget emphasize(BuildContext context, {Key? key, bool reward = false}) {
    if (MediaQuery.disableAnimationsOf(context)) return this;
    return animate(key: key).scaleXY(
      begin: reward ? .74 : .86,
      end: 1,
      duration: reward ? 360.ms : 170.ms,
      curve: reward ? Curves.easeOutBack : Curves.easeOutCubic,
    );
  }
}
