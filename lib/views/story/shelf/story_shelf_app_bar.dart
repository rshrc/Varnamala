import 'package:flutter/material.dart';
import 'package:words625/views/widgets/beta_badge.dart';

/// The Stories tab's app bar.
class StoryShelfAppBar extends StatelessWidget implements PreferredSizeWidget {
  const StoryShelfAppBar({super.key});

  @override
  Size get preferredSize => const Size.fromHeight(56);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      centerTitle: true,
      title: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('Stories'),
          SizedBox(width: 7),
          BetaBadge(compact: true),
        ],
      ),
    );
  }
}
