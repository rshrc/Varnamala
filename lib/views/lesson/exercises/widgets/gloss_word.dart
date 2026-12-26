import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:words625/views/theme.dart';

/// One word of a lesson sentence, underlined, that shows its meaning.
///
/// A touch opens it through the tooltip's own tap trigger. A mouse needs
/// help: Flutter's tooltip shows on hover and treats a click as "dismiss", so
/// on a desktop, clicking the word you wanted explained hid the explanation.
/// A click therefore opens it again here.
class GlossWord extends StatefulWidget {
  const GlossWord({
    required this.word,
    required this.meaning,
    required this.style,
    required this.onOpened,
    super.key,
  });

  final String word;
  final String? meaning;
  final TextStyle? style;
  final VoidCallback onOpened;

  @override
  State<GlossWord> createState() => _GlossWordState();
}

class _GlossWordState extends State<GlossWord> {
  final _tooltip = GlobalKey<TooltipState>();

  void _openForMouse() {
    if (_tooltip.currentState?.ensureTooltipVisible() ?? false) {
      widget.onOpened();
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final known = widget.meaning != null;
    return Tooltip(
      key: _tooltip,
      message: widget.meaning ?? 'No meaning yet',
      triggerMode: TooltipTriggerMode.tap,
      enableFeedback: true,
      onTriggered: widget.onOpened,
      textStyle: TextStyle(
        color: scheme.onPrimaryContainer,
        fontSize: 15,
        fontWeight: FontWeight.w600,
        height: 1.3,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: known ? scheme.primaryContainer : scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: context.appShadowTint.withValues(alpha: 0.18),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: GestureDetector(
        supportedDevices: const {PointerDeviceKind.mouse},
        onTap: _openForMouse,
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: Text(
            widget.word,
            style: widget.style?.copyWith(
              decoration: TextDecoration.underline,
              decorationStyle: TextDecorationStyle.dotted,
              decorationThickness: 2,
              decorationColor: context.appAccent.withValues(alpha: 0.75),
            ),
          ),
        ),
      ),
    );
  }
}
