import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:words625/views/theme.dart';

enum MatchTileState { idle, selected, matched, missed }

/// One word, meaning or letter on the board.
///
/// A word in Word Match shows its own [script] large with the romanized
/// [label] under it, so the learner reads the language rather than a second
/// column of Latin letters. A meaning can carry the First words picture
/// ([art]) beside its English.
class MatchTile extends StatelessWidget {
  const MatchTile({
    required this.label,
    required this.state,
    required this.learning,
    required this.onTap,
    this.script,
    this.art,
    this.isNew = false,
    this.canHear = false,
    super.key,
  });

  final String label;
  final MatchTileState state;

  /// Whether this side holds the language being learned, which takes the
  /// theme's accent so the two columns are easy to tell apart.
  final bool learning;
  final VoidCallback onTap;
  final String? script;
  final String? art;

  /// Never matched before: marked, so a learner knows to work it out.
  final bool isNew;

  /// Tapping it reads it aloud.
  final bool canHear;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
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
    final ink = matched
        ? context.appOn(face)
        : accent ?? (learning ? colors.primary : colors.onSurface);
    final shape = context.appCardShape(accent: accent, depth: 4);
    final main = text.titleMedium?.copyWith(
      fontSize: 18,
      height: 1.15,
      color: ink,
    );

    final script = this.script;
    final art = this.art;
    final Widget content = script != null
        ? Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                script,
                textAlign: TextAlign.center,
                maxLines: 1,
                style: main?.copyWith(fontSize: 21, height: 1.25),
              ),
              Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 1,
                style: text.bodySmall?.copyWith(
                  fontSize: 13,
                  height: 1.1,
                  color: matched ? ink : context.appTextSecondary,
                ),
              ),
            ],
          )
        : art != null
        ? Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SvgPicture.asset(
                art,
                width: 34,
                height: 34,
                excludeFromSemantics: true,
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: main,
                ),
              ),
            ],
          )
        : Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: main,
          );

    final tile = Semantics(
      button: true,
      selected: state == MatchTileState.selected,
      label: script == null ? null : '$script, $label',
      excludeSemantics: script != null,
      child: Material(
        color: face,
        shape: matched
            ? shape.copyWith(edge: edgeColorFor(face), sink: 2)
            : shape,
        clipBehavior: Clip.antiAlias,
        animationDuration: const Duration(milliseconds: 120),
        child: InkWell(
          onTap: onTap,
          child: Stack(
            children: [
              Positioned.fill(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(10, 4, 10, 8),
                  child: Center(
                    // A short board shrinks a two-line word rather than
                    // cutting it.
                    child: FittedBox(fit: BoxFit.scaleDown, child: content),
                  ),
                ),
              ),
              if (isNew && !matched)
                Positioned(top: 5, left: 6, child: _NewMark(color: ink)),
              if (canHear && !matched)
                Positioned(
                  top: 5,
                  right: 6,
                  child: Icon(
                    Icons.volume_up_rounded,
                    size: 14,
                    color: context.appTextSecondary,
                  ),
                ),
            ],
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

class _NewMark extends StatelessWidget {
  const _NewMark({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) => Text(
    'NEW',
    style: Theme.of(context).textTheme.labelSmall?.copyWith(
      fontSize: 9,
      letterSpacing: .6,
      fontWeight: FontWeight.w800,
      color: color,
    ),
  );
}
