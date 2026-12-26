import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:provider/provider.dart';
import 'package:words625/application/theme_notifier.dart';
import 'package:words625/application/theme_provider.dart';
import 'package:words625/core/migration_flags.dart';
import 'package:words625/views/theme.dart';

/// A shortcut to the same device preferences as Settings, including before login.
class ThemeMenu extends ConsumerWidget {
  const ThemeMenu({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = MigrationFlags.useRiverpodTheme
        ? ref.watch(paletteProvider)
        : context.watch<ThemeProvider>().palette;

    return PopupMenuButton<AppPalette>(
      tooltip: 'Choose theme',
      icon: const Icon(Icons.palette_outlined),
      onSelected: (palette) {
        if (MigrationFlags.useRiverpodTheme) {
          ref.read(themeModeProvider.notifier).applyPreset(palette);
        } else {
          context.read<ThemeProvider>().applyPreset(palette);
        }
      },
      itemBuilder: (_) => [
        for (final palette in appPalettes)
          CheckedPopupMenuItem(
            value: palette,
            checked: selected.id == palette.id,
            child: Text(palette.name),
          ),
      ],
    );
  }
}
