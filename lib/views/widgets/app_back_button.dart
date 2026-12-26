// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:auto_route/auto_route.dart';

// Project imports:
import 'package:words625/routing/leave_page.dart';

/// The back arrow of every page that opens over the tabs. Unlike the one an
/// [AppBar] adds by itself, it is there even when the page was opened from a
/// link.
class AppBackButton extends StatelessWidget {
  const AppBackButton({super.key});

  @override
  Widget build(BuildContext context) =>
      BackButton(onPressed: () => context.router.leave());
}
