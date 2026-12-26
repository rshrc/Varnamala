// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:provider/provider.dart';

// Project imports:
import 'package:words625/application/achievements_provider.dart';
import 'package:words625/application/game_provider.dart';
import 'package:words625/domain/achievement.dart';
import 'package:words625/views/theme.dart';
import 'package:words625/views/widgets/action_card.dart';
import 'package:words625/views/widgets/labelled_progress.dart';
import 'package:words625/views/widgets/section_title.dart';

/// The badges on the profile, as slivers: three at first, all of them on
/// request. Every badge is a lazy list row, so "View all" builds only the
/// ones on screen rather than all of them at once.
class Achievements extends StatefulWidget {
  const Achievements({Key? key}) : super(key: key);

  @override
  State<Achievements> createState() => _AchievementsState();
}

class _AchievementsState extends State<Achievements> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final achievements = AchievementsProvider.allAchievements;
    final game = Provider.of<GameProvider>(context, listen: false);

    return StreamBuilder<Map<String, dynamic>>(
      // The shared user document: the same stream on every rebuild, so
      // "View all" no longer resubscribes and blanks every badge's progress.
      initialData: game.latestGameState,
      stream: game.getUserGameStateStream(),
      builder: (context, snapshot) {
        final userData = snapshot.data ?? const <String, dynamic>{};
        final shown = _expanded ? achievements.length : 3;
        final remaining = achievements.length - shown;

        return SliverMainAxisGroup(
          slivers: [
            const SliverToBoxAdapter(child: SectionTitle('Achievements')),
            SliverList.builder(
              itemCount: shown,
              itemBuilder: (context, i) => _AchievementCard(
                achievements[i],
                // Each achievement names the field it reads, so adding a badge
                // is a catalogue entry.
                progress: achievements[i].progressFrom(userData),
              ),
            ),
            if (_expanded || remaining > 0)
              SliverToBoxAdapter(
                child: Center(
                  child: TextButton(
                    onPressed: () => setState(() => _expanded = !_expanded),
                    child: Text(
                      _expanded ? 'Show less' : 'View $remaining more',
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _AchievementCard extends StatelessWidget {
  const _AchievementCard(this.achievement, {required this.progress});

  final Achievement achievement;
  final int progress;

  @override
  Widget build(BuildContext context) {
    final accent = VarnamalaTheme.adaptiveAccent(context, achievement.color);
    final level = achievement.getCurrentLevel(progress);
    final finished = level > achievement.maxLevel;

    return ActionCard(
      icon: achievement.icon,
      accent: accent,
      title: achievement.title,
      subtitle: achievement.description,
      below: LabelledProgress(
        done: progress,
        total: finished ? progress : achievement.getTargetForLevel(level),
        accent: accent,
      ),
      trailing: finished
          ? Icon(Icons.check_circle_rounded, color: accent)
          : Text(
              'Lv. $level',
              style: Theme.of(context).textTheme.labelMedium
                  ?.copyWith(color: accent),
            ),
    );
  }
}
