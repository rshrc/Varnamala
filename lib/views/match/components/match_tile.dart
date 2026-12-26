import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:words625/views/theme.dart';

enum MatchTileState { idle, selected, matched, missed }

/// One word or letter on the board.
class MatchTile extends StatelessWidget {
  const MatchTile({
    required this.label,
    required this.state,
    required this.learning,
    required this.onTap,
    super.key,
  });

  final String label;
  final MatchTileState state;

  /// Whether this side holds the language being learned, which takes the
  /// theme's accent so the two columns are easy to tell apart.
  final bool learning;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final accent = switch (state) {
      MatchTileState.idle => null,
      MatchTileState.selected => colors.primary,
      MatchTileState.matched => context.appSuccess,
      MatchTileState.missed => context.appDanger,
    };
    final matched = state == MatchTileState.matched;
    final face = matched
        ? context.appFill(context.appSuccess)
        : accent == null
        ? colors.surface
        : context.appTint(accent, .14);
    final shape = context.appCardShape(accent: accent, depth: 4);

    final tile = Semantics(
      button: true,
      selected: state == MatchTileState.selected,
      child: Material(
        color: face,
        shape: matched
            ? shape.copyWith(edge: edgeColorFor(face), sink: 2)
            : shape,
        clipBehavior: Clip.antiAlias,
        animationDuration: const Duration(milliseconds: 120),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(10, 4, 10, 8),
            child: Center(
              child: Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontSize: 18,
                  height: 1.15,
                  color: matched
                      ? context.appOn(face)
                      : accent ??
                            (learning ? colors.primary : colors.onSurface),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    if (MediaQuery.disableAnimationsOf(context)) return tile;
    return switch (state) {
      MatchTileState.matched =>
        tile
            .animate()
            .scaleXY(end: 1.05, duration: 120.ms, curve: Curves.easeOut)
            .then()
            .scaleXY(end: .95, duration: 180.ms, curve: Curves.easeInOut),
      MatchTileState.missed => tile.animate().shakeX(
        duration: 320.ms,
        amount: 5,
      ),
      _ => tile,
    };
  }
}
