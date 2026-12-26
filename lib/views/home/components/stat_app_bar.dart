// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:provider/provider.dart';

// Project imports:
import 'package:words625/application/game_provider.dart';
import 'package:words625/views/home/components/language_selector.dart';
import 'package:words625/views/widgets/gems_display.dart';
import 'package:words625/views/widgets/hearts_display.dart';
import 'package:words625/views/widgets/patreon_button.dart';
import 'package:words625/views/widgets/stat_art.dart';
import 'package:words625/views/widgets/stat_count.dart';

class StatAppBar extends StatelessWidget implements PreferredSizeWidget {
  const StatAppBar({Key? key}) : super(key: key);

  @override
  Size get preferredSize => const Size.fromHeight(60);

  @override
  Widget build(BuildContext context) {
    final game = context.read<GameProvider>();
    return AppBar(
      toolbarHeight: 60,
      leadingWidth: LanguageSelector.width,
      leading: const LanguageSelector(),
      titleSpacing: 0,
      title: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 16,
          children: [
            StatCount(StatArt.xp, tooltip: 'Total XP', source: game.score),
            StatCount(
              StatArt.streak,
              tooltip: 'Day streak',
              source: game.streak,
            ),
            const GemsDisplay(),
          ],
        ),
      ),
      actions: [
        IconButton(
          tooltip: 'Hearts and support',
          icon: const Icon(Icons.more_horiz_rounded),
          onPressed: () => showModalBottomSheet<void>(
            context: context,
            showDragHandle: true,
            builder: (_) => const SafeArea(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ListTile(title: Text('Hearts'), trailing: HeartsDisplay()),
                  ListTile(
                    title: Text('Support Varnamala'),
                    trailing: PatreonButton(),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
