import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:words625/core/responsive.dart';
import 'package:words625/views/theme.dart';

/// The theme's full-width scenery with [child] standing in it: the coast in
/// Lagoon, by day or night, and the planet rings in Orbit.
class SceneHero extends StatelessWidget {
  const SceneHero({required this.height, required this.child, super.key});

  final double height;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final coast = context.appColors.scene != AppScene.orbit;
    final daylight = theme.brightness == Brightness.light;
    final scenery = !coast
        ? 'scene_orbit'
        : daylight
        ? 'scene_coast'
        : 'scene_coast_night';
    final hero = SizedBox(
      height: height,
      width: double.infinity,
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          Positioned.fill(
            child: SvgPicture.asset(
              'assets/images/$scenery.svg',
              fit: coast ? BoxFit.fill : BoxFit.contain,
              alignment: Alignment.bottomCenter,
              excludeFromSemantics: true,
            ),
          ),
          if (coast)
            // One pixel low, so no seam of water shows under the wave.
            Positioned(
              left: 0,
              right: 0,
              bottom: -1,
              height: 29,
              child: SvgPicture.asset(
                'assets/images/scene_wave.svg',
                fit: BoxFit.fill,
                colorFilter: ColorFilter.mode(
                  theme.scaffoldBackgroundColor,
                  BlendMode.srcIn,
                ),
                excludeFromSemantics: true,
              ),
            ),
          Positioned.fill(child: child),
        ],
      ),
    );
    // The scenery is drawn for a phone. Across a desktop window it would
    // stretch, so there it is a picture as wide as the column under it.
    if (MediaQuery.sizeOf(context).width <= ContentWidth.column * 1.2) {
      return hero;
    }
    return Center(
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: ContentWidth.column),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.xLarge),
          child: hero,
        ),
      ),
    );
  }
}
