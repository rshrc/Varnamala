// Package imports:
import 'package:auto_route/auto_route.dart';

// Project imports:
import 'package:words625/routing/routing.gr.dart';

extension LeavePage on StackRouter {
  /// Goes back, or home when there is nothing behind this page.
  ///
  /// A page opened from a shared link or refreshed in the browser is the only
  /// one on the stack, so popping alone would leave the learner stuck on it.
  /// Home's own guards take someone who is signed out to the welcome page.
  Future<void> leave() async {
    if (!await maybePop()) await replaceAll([const HomeRoute()]);
  }
}
