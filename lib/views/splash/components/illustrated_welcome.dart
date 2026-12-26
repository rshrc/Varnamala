import 'package:flutter/material.dart';
import 'package:words625/views/app_motion.dart';
import 'package:words625/core/responsive.dart';
import 'package:words625/views/home/mala_welcomes.dart';
import 'package:words625/views/settings/theme_menu.dart';
import 'package:words625/views/theme.dart';
import 'package:words625/views/widgets/scene_hero.dart';

import 'get_started_button.dart';

class IllustratedWelcome extends StatelessWidget {
  const IllustratedWelcome({
    required this.onDemo,
    required this.onAbout,
    required this.onLab,
    super.key,
  });

  final VoidCallback? onDemo;
  final VoidCallback onAbout;
  final VoidCallback? onLab;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final coast = context.appColors.scene != AppScene.orbit;
    final daylight = coast && theme.brightness == Brightness.light;
    final window = MediaQuery.sizeOf(context);
    // Wider than a phone (where SceneHero becomes a rounded picture), the
    // column is a phone screen standing in the window: centred, no taller
    // than a phone, and clear of the top edge. Stretched to a desktop
    // window's height, its spacers opened into gaps a hand tall.
    final standing = window.width > ContentWidth.column * 1.2;
    return Scaffold(
      body: SafeArea(
        child: ContentBounds(
          gutter: false,
          maxWidth: 448,
          child: standing
              ? Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxHeight: (window.height - 48).clamp(0, _standingHeight),
                    ),
                    child: _page(context, theme, coast, daylight),
                  ),
                )
              : _page(context, theme, coast, daylight),
        ),
      ),
    );
  }

  /// The tallest the column grows in a window wider than a phone.
  static const double _standingHeight = 720;

  Widget _page(
    BuildContext context,
    ThemeData theme,
    bool coast,
    bool daylight,
  ) {
    return CustomScrollView(
      slivers: [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              SceneHero(
                height: (MediaQuery.sizeOf(context).height * .445).clamp(
                  252.0,
                  392.0,
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    const Positioned.fill(
                      top: 66,
                      bottom: 34,
                      child: FittedBox(child: MalaWelcomes()),
                    ),
                    Positioned(
                      top: 15,
                      left: 0,
                      right: 0,
                      child: Theme(
                        data: daylight
                            ? theme.copyWith(
                                iconTheme: const IconThemeData(
                                  color: Colors.black87,
                                ),
                              )
                            : theme,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Text(
                              'Varnamala',
                              style: theme.textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: daylight
                                    ? Colors.black87
                                    : theme.colorScheme.primary,
                              ),
                            ),
                            const Align(
                              alignment: Alignment.centerRight,
                              child: ThemeMenu(),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 20, 18, 18),
                child: Column(
                  children: [
                    Text(
                      coast ? 'Find your words.' : 'A world of words.',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Learn languages for free',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ).arrive(context),
              const Spacer(flex: 2),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
                child: Column(
                  children: [
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: onDemo,
                        icon: onDemo == null
                            ? const SizedBox.square(
                                dimension: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.arrow_forward_rounded),
                        iconAlignment: IconAlignment.end,
                        label: const Text('Try a lesson'),
                      ),
                    ).arrive(context, delayMs: 65),
                    const SizedBox(height: 18),
                    const SizedBox(
                      width: double.infinity,
                      child: GetStartedButton(label: 'Sign in with Google'),
                    ),
                    const SizedBox(height: 12),
                    TextButton(
                      onPressed: onAbout,
                      child: const Text('About Varnamala'),
                    ),
                    if (onLab != null)
                      TextButton(
                        onPressed: onLab,
                        child: const Text('Open interactive lab'),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
