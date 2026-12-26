import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:words625/core/enums.dart';
import 'package:words625/domain/league.dart';
import 'package:words625/views/app_motion.dart';
import 'package:words625/views/leaderboard/components/podium.dart';
import 'package:words625/views/theme.dart';
import 'package:words625/views/widgets/identicon.dart';

/// The top three of a league, standing on their steps.
///
/// The steps take the theme's colour. The metals stay small, as rings and
/// numbers, because three rows of solid gold, silver and bronze shout over
/// everyone else.
class LeaguePodium extends StatelessWidget {
  const LeaguePodium({
    required this.users,
    required this.language,
    this.myUserId,
    super.key,
  });

  /// In order. Only the first three are shown, and there may be fewer.
  final List<LeaderboardEntry> users;
  final TargetLanguage language;
  final String? myUserId;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 8),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        for (final place in const [Podium.silver, Podium.gold, Podium.bronze])
          Expanded(
            child: place.index >= users.length
                ? const SizedBox.shrink()
                : _Step(
                    key: ValueKey(users[place.index].userId),
                    place: place,
                    user: users[place.index],
                    xp: users[place.index].leagueXpFor(language.name),
                    isMe: users[place.index].userId == myUserId,
                  ).arrive(context, delayMs: 60 * (2 - place.index)),
          ),
      ],
    ),
  );
}

class _Step extends StatelessWidget {
  const _Step({
    required this.place,
    required this.user,
    required this.xp,
    required this.isMe,
    super.key,
  });

  final Podium place;
  final LeaderboardEntry user;
  final int xp;
  final bool isMe;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final first = place == Podium.gold;
    return Semantics(
      label: '${place.label}: ${user.name}, $xp XP',
      excludeSemantics: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (first)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: SvgPicture.asset('assets/images/crown.svg', width: 34),
            ),
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: place.color,
              shape: BoxShape.circle,
            ),
            child: Identicon(seed: user.avatarSeed, size: first ? 72 : 56),
          ),
          const SizedBox(height: 8),
          Text(
            isMe ? 'You' : user.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: text.titleSmall?.copyWith(
              color: isMe ? context.appAccent : null,
              fontWeight: FontWeight.w900,
            ),
          ),
          Text('$xp XP', style: text.labelMedium),
          const SizedBox(height: 8),
          Container(
            height: switch (place) {
              Podium.gold => 76,
              Podium.silver => 54,
              Podium.bronze => 38,
            },
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: context.appTint(context.appAccent, first ? .24 : .14),
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(
                  first ? AppRadius.large : AppRadius.medium,
                ),
              ),
            ),
            child: Text(
              '${place.index + 1}',
              style: text.headlineMedium?.copyWith(
                fontSize: first ? 36 : 24,
                height: 1,
                color: context.appAccent,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
