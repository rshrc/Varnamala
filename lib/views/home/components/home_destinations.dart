// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:auto_route/auto_route.dart';
import 'package:flutter_svg/flutter_svg.dart';

// Project imports:
import 'package:words625/routing/routing.gr.dart';
import 'package:words625/views/home/components/leaderboard_app_bar.dart';
import 'package:words625/views/home/components/profile_app_bar.dart';
import 'package:words625/views/home/components/shop_app_bar.dart';
import 'package:words625/views/home/components/stat_app_bar.dart';
import 'package:words625/views/story/shelf/story_shelf_app_bar.dart';

/// One entry of the home shell's navigation, shared by the bottom bar the
/// phone gets and the side rail wider windows get, so the two can never drift
/// apart on order, labels, or artwork. Each one is a route of its own under
/// `/home`, listed in `routing.dart`.
enum HomeDestination {
  learn('Learn', LearnRoute(), StatAppBar()),
  // Stories: pictures, read and heard. Second, because after the
  // lessons it is the reason to come back.
  stories('Stories', StoriesRoute(), StoryShelfAppBar()),
  profile('Profile', ProfileRoute(), ProfileAppBar()),
  leagues('Leagues', LeaderboardRoute(), LeaderboardAppBar()),
  // Not "Shop": the tab leads with Flashcards and Match Madness, and a
  // storefront label on a page whose first two cards are practice tools reads
  // like a mislabelled door.
  practice('Practice', ShopRoute(), ShopAppBar());

  const HomeDestination(this.label, this.route, this.appBar);

  final String label;
  final PageRouteInfo route;
  final PreferredSizeWidget appBar;

  String get asset => 'assets/images/nav_$name.svg';

  Widget icon({double size = 30}) =>
      SvgPicture.asset(asset, width: size, height: size);
}
