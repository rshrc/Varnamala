// Flutter imports:
import 'package:words625/views/widgets/maya.dart';
import 'package:flutter/material.dart';

// Package imports:
import 'package:auto_route/annotations.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';

// Project imports:
import 'package:words625/application/language_provider.dart';
import 'package:words625/application/league_provider.dart';
import 'package:words625/core/enums.dart';
import 'package:words625/core/extensions.dart';
import 'package:words625/core/responsive.dart';
import 'package:words625/domain/league.dart';
import 'package:words625/views/app_motion.dart';
import 'package:words625/views/leaderboard/components/league_board.dart';
import 'package:words625/views/leaderboard/components/league_podium.dart';
import 'package:words625/views/leaderboard/components/podium.dart';
import 'package:words625/views/leaderboard/components/league_shield.dart';
import 'package:words625/views/theme.dart';
import 'package:words625/views/widgets/scene_panel.dart';

@RoutePage()
class LeaderboardPage extends StatefulWidget {
  const LeaderboardPage({Key? key}) : super(key: key);

  @override
  State<LeaderboardPage> createState() => _LeaderboardPageState();
}

class _LeaderboardPageState extends State<LeaderboardPage>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: LeagueProvider.leagues.length,
      vsync: this,
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // A league is per language: a Tamil learner competes with Tamil learners.
    // Watched rather than read once, so switching language rebuilds the board.
    final language = context.watch<LanguageProvider>().selectedLanguage;

    return ContentBounds(
      maxWidth: ContentWidth.feed,
      child: Column(
        children: [
          const SizedBox(height: 12),
          _LeagueHeader(controller: _tabController, language: language),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: LeagueProvider.leagues
                  .map(
                    (league) => _LeagueLeaderboardList(
                      key: ValueKey('$league/${language.name}'),
                      league: league,
                      language: language,
                    ),
                  )
                  .toList(growable: false),
            ),
          ),
        ],
      ),
    );
  }
}

class _LeagueLeaderboardList extends StatefulWidget {
  final String league;
  final TargetLanguage language;

  const _LeagueLeaderboardList({
    required this.league,
    required this.language,
    super.key,
  });

  @override
  State<_LeagueLeaderboardList> createState() => _LeagueLeaderboardListState();
}

class _LeagueLeaderboardListState extends State<_LeagueLeaderboardList> {
  int? _previousRank;
  int? _currentRank;
  bool _showRankClimb = false;

  void _updateRank(List<LeaderboardEntry> users) {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    final rank = users.indexWhere((user) => user.userId == uid);
    if (rank == -1) return;
    final oneBasedRank = rank + 1;

    if (_previousRank != null && oneBasedRank < _previousRank!) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        setState(() {
          _currentRank = oneBasedRank;
          _showRankClimb = true;
        });
        Future.delayed(const Duration(seconds: 2), () {
          if (!mounted) return;
          setState(() => _showRankClimb = false);
        });
      });
    } else {
      _currentRank = oneBasedRank;
    }

    _previousRank = oneBasedRank;
  }

  @override
  Widget build(BuildContext context) {
    final leagues = context.read<LeagueProvider>();
    return StreamBuilder<List<LeaderboardEntry>>(
      // Shared and kept: the last standings draw at once, then refresh.
      initialData: leagues.latestLeaderboard(
        widget.league,
        widget.language.name,
      ),
      stream: leagues.getLeagueLeaderboard(widget.league, widget.language.name),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting &&
            !snapshot.hasData) {
          return Center(
            child: CircularProgressIndicator(
              color: context.appAccent,
              strokeWidth: 3,
            ),
          );
        }

        final users = snapshot.data ?? const <LeaderboardEntry>[];
        _updateRank(users);
        if (users.isEmpty) {
          return Center(
            child: Text(
              'No users in ${widget.league.toTitleCase} yet',
              style: Theme.of(context).textTheme.bodyLarge
                  ?.copyWith(color: context.appTextSecondary),
            ),
          );
        }

        final uid = FirebaseAuth.instance.currentUser?.uid;
        final myIndex = users.indexWhere((user) => user.userId == uid);
        final visible = users.take(LeagueProvider.boardSize).toList();
        // A learner below the cut still gets their own row, pinned under the
        // board, so the leaderboard always answers "where am I".
        final showPinnedSelf = myIndex >= visible.length;

        return Stack(
          children: [
            ListView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
              children: [
                _YourHandleNote(
                  handle: myIndex == -1 ? null : users[myIndex].name,
                ),
                LeaguePodium(
                  users: visible,
                  language: widget.language,
                  myUserId: uid,
                ),
                // The board lays itself out so a change of standing is a
                // move, not a redraw.
                if (visible.length > Podium.values.length)
                  LeagueBoard(
                    users: visible.sublist(Podium.values.length),
                    firstRank: Podium.values.length + 1,
                    language: widget.language,
                    myUserId: uid,
                  ),
                if (showPinnedSelf) ...[
                  const SizedBox(height: 10),
                  LeagueBoard(
                    users: [users[myIndex]],
                    firstRank: myIndex + 1,
                    language: widget.language,
                    myUserId: uid,
                  ),
                ],
              ],
            ),
            Align(
              alignment: Alignment.topCenter,
              child: AnimatedSlide(
                offset: _showRankClimb ? Offset.zero : const Offset(0, -1.4),
                duration: const Duration(milliseconds: 360),
                curve: Curves.easeOutBack,
                child: AnimatedOpacity(
                  opacity: _showRankClimb ? 1 : 0,
                  duration: const Duration(milliseconds: 280),
                  child: _RankClimbCard(rank: _currentRank ?? 0),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _RankClimbCard extends StatelessWidget {
  final int rank;

  const _RankClimbCard({required this.rank});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: ShapeDecoration(
        color: context.appSurface,
        shape: context.appCardShape(accent: context.appWarning),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Maya('league_up', size: 44),
          const SizedBox(width: 8),
          Text(
            'You climbed to #$rank',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
              color: context.appWarning,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _LeagueHeader extends StatelessWidget {
  final TabController controller;
  final TargetLanguage language;

  const _LeagueHeader({required this.controller, required this.language});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          AnimatedBuilder(
            animation: controller,
            builder: (context, _) {
              final league = LeagueProvider.leagues[controller.index];
              return ScenePanel(
                art: LeagueShield(league)
                    .emphasize(context, key: ValueKey(league)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${league.toTitleCase} League',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${language.name.toTitleCase} · Ranked by XP',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 4),
          TabBar(
            controller: controller,
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            labelPadding: const EdgeInsets.symmetric(horizontal: 12),
            tabs: LeagueProvider.leagues
                .map((league) => Tab(text: league.toTitleCase))
                .toList(growable: false),
          ),
        ],
      ),
    );
  }
}

class _YourHandleNote extends StatelessWidget {
  const _YourHandleNote({required this.handle});

  final String? handle;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodySmall;
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 6, 12, 14),
      child: Text.rich(
        TextSpan(
          children: [
            const TextSpan(text: 'Public handles only. '),
            if (handle == null)
              const TextSpan(text: 'Finish a lesson to join the board.')
            else ...[
              const TextSpan(text: 'You appear as '),
              TextSpan(
                text: handle,
                style: style?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: context.appAccent,
                ),
              ),
            ],
          ],
        ),
        textAlign: TextAlign.center,
        style: style,
      ),
    );
  }
}
