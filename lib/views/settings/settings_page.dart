// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:auto_route/auto_route.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';
import 'package:streaming_shared_preferences/streaming_shared_preferences.dart';

// Project imports:
import 'package:words625/views/widgets/app_back_button.dart';
import 'package:words625/application/audio_controller.dart';
import 'package:words625/application/theme_notifier.dart';
import 'package:words625/application/theme_provider.dart';
import 'package:words625/core/migration_flags.dart';
import 'package:words625/core/responsive.dart';
import 'package:words625/di/injection.dart';
import 'package:words625/service/locator.dart';
import 'package:words625/views/auth/components/logout_button.dart';
import 'package:words625/views/settings/open_source_card.dart';
import 'package:words625/views/settings/whats_new_card.dart';
import 'package:words625/views/theme.dart';

@RoutePage()
class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ThemeMode currentThemeMode;
    final void Function(ThemeMode) setThemeMode;
    final AppPalette currentPalette;
    final void Function(AppPalette) setPalette;
    if (MigrationFlags.useRiverpodTheme) {
      currentThemeMode = ref.watch(themeModeProvider);
      setThemeMode = ref.read(themeModeProvider.notifier).setThemeMode;
      currentPalette = ref.watch(paletteProvider);
      setPalette = ref.read(themeModeProvider.notifier).applyPreset;
    } else {
      final theme = context.watch<ThemeProvider>();
      currentThemeMode = theme.themeMode;
      setThemeMode = theme.setThemeMode;
      currentPalette = theme.palette;
      setPalette = theme.applyPreset;
    }
    final demoCount = getIt<AppPrefs>().preferences
        .getInt(PrefsConstants.demoCount, defaultValue: 0)
        .getValue();

    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        title: const Text('Settings'),
      ),
      body: ContentBounds(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
          children: [
            _SettingsCard(
              title: 'Theme',
              child: Row(
                children: [
                  for (final palette in appPalettes) ...[
                    if (palette != appPalettes.first) const SizedBox(width: 12),
                    Expanded(
                      child: ChoiceChip(
                        showCheckmark: false,
                        selected: currentPalette.id == palette.id,
                        side: currentPalette.id == palette.id
                            ? BorderSide(
                                color: Theme.of(context).colorScheme.primary,
                                width: 2,
                              )
                            : null,
                        onSelected: (selected) {
                          if (selected) setPalette(palette);
                        },
                        labelPadding: EdgeInsets.zero,
                        label: SizedBox(
                          width: double.infinity,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SvgPicture.asset(
                                palette.scene == AppScene.orbit
                                    ? 'assets/images/scene_saturn.svg'
                                    : 'assets/images/scene_lagoon.svg',
                                height: 58,
                                excludeFromSemantics: true,
                              ),
                              Text(palette.name),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 14),
            _SettingsCard(
              title: 'Brightness',
              child: SegmentedButton<ThemeMode>(
                expandedInsets: EdgeInsets.zero,
                style: SegmentedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                ),
                segments: const [
                  ButtonSegment(value: ThemeMode.system, label: Text('System')),
                  ButtonSegment(value: ThemeMode.light, label: Text('Light')),
                  ButtonSegment(value: ThemeMode.dark, label: Text('Dark')),
                ],
                selected: {currentThemeMode},
                onSelectionChanged: (selection) {
                  setThemeMode(selection.first);
                },
                showSelectedIcon: false,
              ),
            ),
            const SizedBox(height: 14),
            _SettingsCard(
              title: 'Audio',
              child: PreferenceBuilder<bool>(
                preference: getIt<AppPrefs>().preferences.getBool(
                  AudioController.preferenceKey,
                  defaultValue: true,
                ),
                builder: (context, enabled) => SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  secondary: Icon(
                    enabled
                        ? Icons.volume_up_rounded
                        : Icons.volume_off_rounded,
                  ),
                  title: const Text('Sound effects'),
                  subtitle: const Text(
                    'Answer feedback, lesson celebrations and Maya’s call',
                  ),
                  value: enabled,
                  onChanged: (value) => getIt<AppPrefs>().setBool(
                    AudioController.preferenceKey,
                    value: value,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),
            _SettingsCard(
              title: 'Handwriting',
              child: PreferenceBuilder<bool>(
                preference: getIt<AppPrefs>().preferences.getBool(
                  PrefsConstants.strokeGuides,
                  defaultValue: true,
                ),
                builder: (context, enabled) => SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  secondary: const Icon(Icons.gesture_rounded),
                  title: const Text('Stroke guides'),
                  subtitle: const Text(
                    'Show where to start and which way to draw Kannada letters.',
                  ),
                  value: enabled,
                  onChanged: (value) => getIt<AppPrefs>().setBool(
                    PrefsConstants.strokeGuides,
                    value: value,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),
            _SettingsCard(
              title: 'Learning path',

              child: PreferenceBuilder<bool>(
                preference: getIt<AppPrefs>().preferences.getBool(
                  PrefsConstants.unlockAllLevels,
                  defaultValue: false,
                ),
                builder: (context, unlocked) => SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  secondary: Icon(
                    unlocked
                        ? Icons.lock_open_rounded
                        : Icons.lock_outline_rounded,
                    color: unlocked ? context.appWarning : context.appSuccess,
                  ),
                  title: const Text('Unlock all levels'),
                  subtitle: Text(
                    unlocked
                        ? 'Free navigation is on. Your actual progress is unchanged.'
                        : 'Levels unlock gradually as you complete the path.',
                  ),
                  value: unlocked,
                  onChanged: (value) => _setAllLevelsUnlocked(context, value),
                ),
              ),
            ),
            const SizedBox(height: 14),
            _SettingsCard(
              title: 'Demo privacy',
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.secondaryContainer,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.privacy_tip_outlined,
                    color: Theme.of(context).colorScheme.onSecondaryContainer,
                  ),
                ),
                title: Text('$demoCount demos started on this device'),
                subtitle: const Text(
                  'Demo questions, answers, and progress are not written to Firebase.',
                ),
              ),
            ),
            const SizedBox(height: 14),
            const OpenSourceCard(),
            const SizedBox(height: 14),
            const WhatsNewCard(),
            const SizedBox(height: 14),
            const _SettingsCard(
              title: 'Account',
              child: Column(
                children: [
                  Text(
                    'Signing out removes this account from the app. Your theme and local demo count stay on this device.',
                  ),
                  SizedBox(height: 18),
                  LogoutButton(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _setAllLevelsUnlocked(
    BuildContext context,
    bool unlocked,
  ) async {
    if (unlocked) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          icon: Icon(Icons.warning_amber_rounded, color: context.appWarning),
          title: const Text('Unlock every level?'),
          // Constrained and scrollable: AlertDialog imposes no height limit of
          // its own, so on a short window - or at 200% text scale - this
          // paragraph simply overflowed off the bottom.
          content: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: ContentWidth.column),
            child: const SingleChildScrollView(
              child: Text(
                'Locking is there to make sure learning is enforced and '
                'gradual, and to help maintain discipline.\n\n'
                'Unlocking lets you jump around, but it does not mark anything '
                'complete or award XP and gems. You can lock the path again at '
                'any time and it will return to your real progress.',
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => dialogContext.router.pop(false),
              child: const Text('Keep locked'),
            ),
            FilledButton(
              onPressed: () => dialogContext.router.pop(true),
              child: const Text('Unlock all'),
            ),
          ],
        ),
      );
      if (confirmed != true) return;
    }

    await getIt<AppPrefs>().setBool(
      PrefsConstants.unlockAllLevels,
      value: unlocked,
    );
    if (!context.mounted || unlocked) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('The learning path now follows your progress again.'),
      ),
    );
  }
}

class _SettingsCard extends StatelessWidget {
  const _SettingsCard({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 19),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 14),
            child,
          ],
        ),
      ),
    );
  }
}
