// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:auto_route/auto_route.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';

// Project imports:
import 'package:words625/application/game_provider.dart';
import 'package:words625/application/gems_provider.dart';
import 'package:words625/application/language_provider.dart';
import 'package:words625/core/responsive.dart';
import 'package:words625/routing/routing.gr.dart';
import 'package:words625/views/auth/components/logout_button.dart';
import 'package:words625/views/theme.dart';
import 'package:words625/views/widgets/scene_panel.dart';
import 'package:words625/views/widgets/action_card.dart';
import 'package:words625/views/widgets/icon_tile.dart';
import 'package:words625/views/widgets/labelled_progress.dart';
import 'package:words625/views/widgets/maya.dart';
import 'package:words625/views/widgets/section_title.dart';

@RoutePage()
class ShopPage extends StatelessWidget {
  const ShopPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Flashcards used to sit at the top of the course path, above the first
    // node, which put a side tool in front of the main thing the screen is
    // for. It belongs with the other practice tools.
    final language = context.watch<LanguageProvider>().selectedLanguage;

    final game = context.read<GameProvider>();
    return StreamBuilder<Map<String, dynamic>>(
      // Shared and kept, so a rebuild does not resubscribe, and a return to
      // the tab draws the last state at once.
      initialData: game.latestGameState,
      stream: game.getUserGameStateStream(),
      builder: (context, snapshot) {
        final gameState = snapshot.data ?? const <String, dynamic>{};
        final repairRequired =
            gameState['streakRepairRequired'] as bool? ?? false;
        final repairProgress = (gameState['streakRepairProgress'] as num? ?? 0)
            .toInt();
        final repairTarget =
            (gameState['streakRepairTarget'] as num? ??
                    GameProvider.defaultStreakRepairTarget)
                .toInt();
        final followRewardClaimed =
            gameState['followRewardClaimed'] as bool? ?? false;
        final validatedShareCount =
            (gameState['validatedShareCount'] as num? ?? 0).toInt();
        final claimedShareCount = (gameState['claimedShareCount'] as num? ?? 0)
            .toInt();
        final canClaimShare = validatedShareCount > claimedShareCount;

        return ContentBounds(
          maxWidth: ContentWidth.feed,
          child: CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              const SliverToBoxAdapter(child: SizedBox(height: 8)),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                  child: ScenePanel(
                    art: const Maya('match_madness', size: 72),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Match Madness',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Pair words or letters against the clock.',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        const SizedBox(height: 10),
                        FilledButton.icon(
                          style: compactButton,
                          onPressed: () =>
                              context.router.push(const MatchWordsRoute()),
                          icon: const Icon(Icons.bolt_rounded),
                          label: const Text('Play'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: ShopItem(
                  icon: Icons.style_rounded,
                  iconColor: context.appViolet,
                  label: 'Flashcard review',
                  description: 'Revisit words from your lessons.',
                  buttonLabel: 'Review',
                  onTap: () =>
                      context.router.push(FlashcardsRoute(language: language)),
                ),
              ),
              SliverToBoxAdapter(
                child: Card(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 5,
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 6,
                    ),
                    leading: SvgPicture.asset(
                      'assets/images/nav_script.svg',
                      width: 46,
                      height: 46,
                    ),
                    title: const Text('Script practice'),
                    subtitle: const Text(
                      'Hear letters and practise writing them.',
                    ),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => context.router.push(const ScriptRoute()),
                  ),
                ),
              ),
              const SliverToBoxAdapter(child: SectionTitle('Daily streak')),
              SliverToBoxAdapter(
                child: ShopItem(
                  icon: Icons.local_fire_department_rounded,
                  iconColor: context.appWarning,
                  label: repairRequired
                      ? 'Repair your streak'
                      : 'Streak active',
                  description: repairRequired
                      ? 'Keep answering questions to win it back.'
                      : 'Your streak is healthy. Keep learning daily.',
                  progress: repairRequired
                      ? (repairProgress, repairTarget)
                      : null,
                ),
              ),
              const SliverToBoxAdapter(
                child: SectionTitle('Community rewards'),
              ),
              SliverToBoxAdapter(
                child: ShopItem(
                  icon: Icons.person_add_alt_rounded,
                  iconColor: context.appSuccess,
                  label: 'Follow reward',
                  description:
                      'Follow other learners for a one-time gem reward.',
                  buttonLabel: followRewardClaimed ? 'Claimed' : 'Claim',
                  onTap: followRewardClaimed
                      ? null
                      : () => _handleCommunityClaim(
                          context,
                          CommunityAction.follow,
                        ),
                ),
              ),
              SliverToBoxAdapter(
                child: ShopItem(
                  icon: Icons.flash_on_rounded,
                  iconColor: context.appViolet,
                  label: 'Share reward',
                  description: 'Earn gems when your share is verified.',
                  buttonLabel: canClaimShare ? 'Claim' : 'Pending',
                  onTap: canClaimShare
                      ? () => _handleCommunityClaim(
                          context,
                          CommunityAction.validatedShare,
                        )
                      : null,
                ),
              ),
              const SliverToBoxAdapter(
                child: SectionTitle(
                  'Outfits',
                  subtitle: 'Coming soon for Maya',
                ),
              ),
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    spacing: 10,
                    children: [
                      Expanded(child: _Outfit('Formal', Icons.work_rounded)),
                      Expanded(
                        child: _Outfit('Tracksuit', Icons.sports_rounded),
                      ),
                      Expanded(
                        child: _Outfit(
                          'Super Maya',
                          Icons.auto_awesome_rounded,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(16, 32, 16, 0),
                  child: LogoutButton(),
                ),
              ),
              const SliverPadding(padding: EdgeInsets.only(bottom: 24)),
            ],
          ),
        );
      },
    );
  }

  Future<void> _handleCommunityClaim(
    BuildContext context,
    CommunityAction action,
  ) async {
    final success = await context.read<GemsProvider>().claimCommunityReward(
      action,
    );
    if (!context.mounted) return;

    final background = context.appFill(
      success ? context.appSuccess : context.appDanger,
    );
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? 'Reward claimed. Keep learning and contributing.'
              : 'Validation pending or already claimed.',
          style: TextStyle(color: context.appOn(background)),
        ),
        backgroundColor: background,
      ),
    );
  }
}

/// One thing to do in Practice, with its button or its progress.
class ShopItem extends StatelessWidget {
  const ShopItem({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.description,
    this.buttonLabel,
    this.onTap,
    this.progress,
    super.key,
  });

  final IconData icon;
  final Color iconColor;
  final String label;
  final String description;

  /// Shown greyed out while there is no [onTap].
  final String? buttonLabel;
  final VoidCallback? onTap;

  /// How far along, out of how many.
  final (int, int)? progress;

  @override
  Widget build(BuildContext context) => ActionCard(
    icon: icon,
    accent: iconColor,
    title: label,
    subtitle: description,
    below: switch (progress) {
      (final done, final total) => LabelledProgress(
        done: done,
        total: total,
        accent: iconColor,
      ),
      null => null,
    },
    trailing: switch (buttonLabel) {
      final label? => FilledButton(
        onPressed: onTap,
        style: compactButton,
        child: Text(label),
      ),
      null => null,
    },
  );
}

class _Outfit extends StatelessWidget {
  const _Outfit(this.label, this.icon);

  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Card(
    margin: EdgeInsets.zero,
    child: Padding(
      padding: const EdgeInsets.fromLTRB(6, 14, 6, 17),
      child: Column(
        children: [
          IconTile(icon, accent: context.appTextSecondary),
          const SizedBox(height: 8),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelMedium,
          ),
        ],
      ),
    ),
  );
}
