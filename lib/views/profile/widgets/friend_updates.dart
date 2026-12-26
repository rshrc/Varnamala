// Flutter imports:
import 'package:flutter/material.dart';

import 'package:auto_route/auto_route.dart';

// Project imports:
import 'package:words625/routing/routing.gr.dart';
import 'package:words625/views/theme.dart';
import 'package:words625/views/widgets/action_card.dart';

class FriendUpdates extends StatelessWidget {
  const FriendUpdates({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ActionCard(
      icon: Icons.celebration_rounded,
      accent: context.appWarning,
      title: 'Friend updates',
      subtitle: 'See badges and send hi-fives',
      trailing: Icon(
        Icons.chevron_right_rounded,
        color: context.appTextSecondary,
      ),
      onTap: () => context.router.push(const ActivityFeedRoute()),
    );
  }
}
