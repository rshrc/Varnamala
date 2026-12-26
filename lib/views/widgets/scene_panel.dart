import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:words625/views/theme.dart';

/// A short introduction with artwork from the learner's path.
///
/// One flat tint of the theme's colour, with the art standing at the right and
/// breaking out of the top edge. It used to be the course path's sky gradient,
/// which looked washed out beside the flat cards around it.
class ScenePanel extends StatelessWidget {
  const ScenePanel({required this.child, this.art, super.key});

  final Widget child;
  final Widget? art;

  /// How far the art may stand above the panel. Reserved as space above it,
  /// so the art never covers whatever sits on top.
  static const double _rise = 22;

  static const double _artSize = 112;

  /// The panel's shortest height: the art, less its rise and inset.
  static const double _minHeight = _artSize - _rise + _artInset;

  static const double _artInset = 6;

  @override
  Widget build(BuildContext context) {
    final orbit = context.appColors.scene == AppScene.orbit;
    final tint = context.appTint(Theme.of(context).colorScheme.primary, .12);
    return Padding(
      padding: const EdgeInsets.only(top: _rise),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              color: tint,
              borderRadius: BorderRadius.circular(AppRadius.large),
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: _minHeight),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(18, 12, _artSize + 8, 12),
                // As tall as its content (at least the art's base), as wide
                // as the panel is given.
                child: Align(
                  alignment: Alignment.centerLeft,
                  heightFactor: 1,
                  child: child,
                ),
              ),
            ),
          ),
          Positioned(
            right: _artInset,
            bottom: _artInset,
            width: _artSize,
            height: _artSize,
            // Scaled to the slot and stood on its base, whatever size the
            // caller drew it at.
            child: FittedBox(
              alignment: Alignment.bottomCenter,
              child:
                  art ??
                  SvgPicture.asset(
                    orbit
                        ? 'assets/images/scene_saturn.svg'
                        : 'assets/images/scene_lagoon.svg',
                    excludeFromSemantics: true,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
