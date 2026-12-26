import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:words625/routing/leave_page.dart';
import 'package:words625/application/match_provider.dart';
import 'package:words625/core/enums.dart';
import 'package:words625/core/responsive.dart';
import 'package:words625/courses/alphabets/alphabets.dart';
import 'package:words625/views/theme.dart';
import 'package:words625/views/widgets/maya.dart';
import 'package:words625/views/widgets/scene_hero.dart';

/// The way in: what the game is, and which of the two to play.
class MatchModePicker extends StatelessWidget {
  const MatchModePicker({
    required this.language,
    required this.onPick,
    super.key,
  });

  final TargetLanguage language;
  final ValueChanged<MatchMode> onPick;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final height = MediaQuery.sizeOf(context).height;
    return SingleChildScrollView(
      child: Column(
        children: [
          SceneHero(
            height: (height * .42).clamp(210.0, 360.0),
            child: Stack(
              children: [
                const Positioned.fill(
                  top: 28,
                  bottom: 26,
                  child: FittedBox(child: Maya('match_madness', size: 220)),
                ),
                Positioned(
                  top: 10,
                  left: 12,
                  child: IconButton.filled(
                    tooltip: 'Close',
                    style: IconButton.styleFrom(
                      backgroundColor: context.appSurface,
                      foregroundColor: context.appTextPrimary,
                    ),
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () => context.router.leave(),
                  ),
                ),
              ],
            ),
          ),
          ContentBounds(
            maxWidth: ContentWidth.column,
            gutter: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              child: Column(
                children: [
                  Text(
                    'Match Madness',
                    textAlign: TextAlign.center,
                    style: text.headlineMedium,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Beat the ${MatchProvider.startingSeconds}-second clock.',
                    textAlign: TextAlign.center,
                    style: text.bodyLarge?.copyWith(
                      color: context.appTextSecondary,
                    ),
                  ),
                  const SizedBox(height: 22),
                  _ModeCard(
                    mode: MatchMode.words,
                    accent: context.appAccent,
                    badge: const Icon(Icons.translate_rounded, size: 28),
                    onTap: () => onPick(MatchMode.words),
                  ),
                  const SizedBox(height: 12),
                  _ModeCard(
                    mode: MatchMode.alphabet,
                    accent: Theme.of(context).colorScheme.secondary,
                    badge: Text(getLanguageVowels(language).keys.first),
                    onTap: () => onPick(MatchMode.alphabet),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ModeCard extends StatelessWidget {
  const _ModeCard({
    required this.mode,
    required this.accent,
    required this.badge,
    required this.onTap,
  });

  final MatchMode mode;
  final Color accent;
  final Widget badge;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final onAccent = Theme.of(context).colorScheme.onPrimary;
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      shape: context.appCardShape(depth: 4),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 14, 12, 18),
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                alignment: Alignment.center,
                decoration: ShapeDecoration(
                  color: accent,
                  shape: RaisedBorder(
                    edge: edgeColorFor(accent),
                    radius: AppRadius.large,
                    depth: 4,
                  ),
                ),
                child: IconTheme.merge(
                  data: IconThemeData(color: onAccent),
                  child: DefaultTextStyle.merge(
                    style: TextStyle(
                      color: onAccent,
                      fontSize: 26,
                      height: 1.2,
                      fontWeight: FontWeight.w800,
                    ),
                    child: badge,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(mode.title, style: text.titleLarge),
                    Text(mode.blurb, style: text.bodyMedium),
                  ],
                ),
              ),
              Icon(Icons.play_arrow_rounded, color: accent, size: 30),
            ],
          ),
        ),
      ),
    );
  }
}
