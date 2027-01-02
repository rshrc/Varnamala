// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:auto_route/auto_route.dart';
import 'package:provider/provider.dart';

// Project imports:
import 'package:words625/routing/leave_page.dart';
import 'package:words625/application/game_provider.dart';
import 'package:words625/application/language_provider.dart';
import 'package:words625/application/match_provider.dart';
import 'package:words625/core/enums.dart';
import 'package:words625/core/responsive.dart';
import 'package:words625/views/match/components/match_board.dart';
import 'package:words625/views/match/components/match_mode_picker.dart';
import 'package:words625/views/match/components/match_results.dart';
import 'package:words625/views/theme.dart';

/// Match Madness: an endless run where the clock is the only thing standing
/// between you and a bigger score.
class MatchPage extends StatefulWidget {
  const MatchPage({Key? key}) : super(key: key);

  @override
  State<MatchPage> createState() => _MatchPageState();
}

class _MatchPageState extends State<MatchPage> {
  MatchMode? _mode;
  bool _scoreBanked = false;
  bool _preparing = false;

  // Held directly rather than read from context, so the score can still be
  // banked while the route is on its way out.
  GameProvider? _game;
  MatchProvider? _match;

  /// Match Madness is played in one language, and its XP belongs to that
  /// language's league. Captured here for the same reason as the providers:
  /// the score is banked while the route is already leaving.
  TargetLanguage? _language;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _game = context.read<GameProvider>();
    _match = context.read<MatchProvider>();
    _language = context.read<LanguageProvider>().selectedLanguage;
    if (!_preparing) {
      _preparing = true;
      // Read now, while the learner is looking at the picker, so Word Match
      // starts at once.
      _match?.prepare(_language!);
    }
  }

  /// XP earned in Match Madness counts like any other lesson: it goes through
  /// the same transaction that also advances the streak and daily goal.
  ///
  /// Called on every way out of the game — running out of time, closing the
  /// screen, swiping back — because quitting a good run and losing the points
  /// would feel like a bug.
  Future<void> _bankScore() async {
    final match = _match;
    if (_scoreBanked || match == null || match.score <= 0) return;
    _scoreBanked = true;
    final game = _game;
    if (game == null) return;
    await game.incrementScore(match.score, language: _language?.name);
    // Feeds the Match Madness badges.
    await game.bumpStat('matchGamesPlayed');
    await game.bumpStat('matchRoundsCleared', by: match.round);
    await game.recordBest('matchBestScore', match.score);
    await game.recordBest('matchBestCombo', match.bestCombo);
  }

  void _play(MatchMode mode) {
    setState(() {
      _mode = mode;
      _scoreBanked = false;
    });
    _match?.start(mode);
  }

  @override
  void dispose() {
    _match?.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) _bankScore();
      },
      child: Scaffold(
        body: _mode == null
            ? SafeArea(
                child: MatchModePicker(language: _language!, onPick: _play),
              )
            : Consumer<MatchProvider>(
                builder: (context, match, _) {
                  if (!match.isReady) return const _NotEnoughContent();
                  if (match.isGameOver) {
                    // Bank as soon as the clock stops, so the total on the
                    // results screen is already safely stored.
                    WidgetsBinding.instance.addPostFrameCallback(
                      (_) => _bankScore(),
                    );
                    return SafeArea(
                      child: MatchResults(
                        match: match,
                        onPlayAgain: () => _play(match.mode),
                        onExit: () => context.router.leave(),
                      ),
                    );
                  }
                  return DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: context.appPathGradient,
                    ),
                    child: SafeArea(child: MatchBoard(match: match)),
                  );
                },
              ),
      ),
    );
  }
}

class _NotEnoughContent extends StatelessWidget {
  const _NotEnoughContent();

  @override
  Widget build(BuildContext context) {
    return ContentBounds(
      maxWidth: ContentWidth.column,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 40),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Start your first lesson, and its words will be here to match.',
                textAlign: TextAlign.center,
                style: TextStyle(color: context.appTextSecondary, height: 1.4),
              ),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: () => context.router.leave(),
                child: const Text('Go back'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
