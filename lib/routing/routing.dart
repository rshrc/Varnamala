// Package imports:
import 'package:auto_route/auto_route.dart';
import 'package:firebase_auth/firebase_auth.dart';

// Project imports:
import 'package:words625/routing/routing.gr.dart';
import 'package:words625/di/injection.dart';
import 'package:words625/service/language_preference_service.dart';
import 'package:words625/service/locator.dart';

@AutoRouterConfig(replaceInRouteName: 'Page,Route')
class AppRouter extends RootStackRouter {
  late final AutoRouteGuard _authGuard = _FirebaseAuthGuard();
  late final AutoRouteGuard _languageGuard = _LanguageSelectionGuard();
  late final AutoRouteGuard _argsGuard = _ArgsGuard();

  @override
  RouteType get defaultRouteType => const RouteType.cupertino();
  @override
  List<AutoRoute> get routes => [
    // Every page names its own address. Left out, AutoRoute makes one from
    // the class name, and learners saw /lang-choice-route in the bar.
    AutoRoute(page: SplashRoute.page, path: '/', initial: true),
    AutoRoute(page: InteractiveLessonDemoRoute.page, path: '/interactive-lab'),
    // Unguarded, like the lesson lab. Both exist to be shown to somebody,
    // which is hard to do from behind a sign-in wall - and the league is
    // the one screen a maintainer cannot demonstrate on their own account,
    // because maintainers are excluded from the standings.
    AutoRoute(page: LeagueDemoRoute.page, path: '/league-lab'),
    AutoRoute(page: ShowcaseRoute.page, path: '/showcase'),
    // One episode of a story, unguarded so it can be shared with somebody who
    // has no account. `?lang=hi&episode=s1e02` picks the telling and episode.
    AutoRoute(page: StoryReaderRoute.page, path: '/story'),
    // The address it was first shared under.
    RedirectRoute(path: '/katha-lab', redirectTo: '/story'),
    AutoRoute(page: OnboardingRoute.page, path: '/onboarding'),
    AutoRoute(page: DemoLessonRoute.page, path: '/try', guards: [_argsGuard]),
    AutoRoute(
      page: FlashcardsRoute.page,
      path: '/flashcards',
      guards: [_argsGuard],
    ),
    AutoRoute(
      page: ShowcaseLessonRoute.page,
      path: '/showcase/lesson',
      guards: [_argsGuard],
    ),
    AutoRoute(page: ShowcaseCourseTreeRoute.page, path: '/showcase/path'),
    AutoRoute(
      page: ShowcaseCharacterPracticeRoute.page,
      path: '/showcase/letters',
    ),
    AutoRoute(page: ShowcaseMatchRoute.page, path: '/showcase/match'),
    RedirectRoute(path: '/login', redirectTo: '/'),
    AutoRoute(page: LoginRoute.page, path: '/sign-in'),
    AutoRoute(
      page: LangChoiceRoute.page,
      path: '/choose-language',
      guards: [_authGuard],
    ),
    RedirectRoute(path: '/home/script', redirectTo: '/script'),
    AutoRoute(
      page: ScriptRoute.page,
      path: '/script',
      guards: [_authGuard, _languageGuard],
    ),
    // The tabs, in the order `HomeDestination` shows them. Each has its own
    // address, so the browser's back button and a refresh both keep the tab.
    AutoRoute(
      page: HomeRoute.page,
      path: '/home',
      guards: [_authGuard, _languageGuard],
      children: [
        AutoRoute(page: LearnRoute.page, path: 'learn', initial: true),
        AutoRoute(page: StoriesRoute.page, path: 'stories'),
        AutoRoute(page: ProfileRoute.page, path: 'profile'),
        AutoRoute(page: LeaderboardRoute.page, path: 'leagues'),
        AutoRoute(page: ShopRoute.page, path: 'practice'),
      ],
    ),
    // Addresses from before every page named its own.
    RedirectRoute(path: '/home-route', redirectTo: '/home'),
    RedirectRoute(path: '/splash-route', redirectTo: '/'),
    RedirectRoute(path: '/login-route', redirectTo: '/sign-in'),
    RedirectRoute(path: '/lang-choice-route', redirectTo: '/choose-language'),
    RedirectRoute(path: '/settings-route', redirectTo: '/settings'),
    RedirectRoute(path: '/match-words-route', redirectTo: '/match'),
    RedirectRoute(path: '/activity-feed-route', redirectTo: '/activity'),
    AutoRoute(
      page: LessonRoute.page,
      path: '/lesson',
      guards: [_authGuard, _languageGuard, _argsGuard],
    ),
    AutoRoute(
      page: VowelAndConsonantLearningRoute.page,
      path: '/letters',
      guards: [_authGuard, _languageGuard, _argsGuard],
    ),
    AutoRoute(
      page: MatchWordsRoute.page,
      path: '/match',
      guards: [_authGuard, _languageGuard],
    ),
    AutoRoute(
      page: SettingsRoute.page,
      path: '/settings',
      guards: [_authGuard, _languageGuard],
    ),
    AutoRoute(
      page: ActivityFeedRoute.page,
      path: '/activity',
      guards: [_authGuard, _languageGuard],
    ),
    // An address nobody has goes to the start rather than a blank page.
    RedirectRoute(path: '*', redirectTo: '/'),
  ];
}

/// Sends a page home when it was opened without what it needs to show, such as
/// a lesson's course. That is what a refresh in the middle of a lesson does.
class _ArgsGuard extends AutoRouteGuard {
  @override
  Future<void> onNavigation(
    NavigationResolver resolver,
    StackRouter router,
  ) async {
    if (resolver.route.args != null) {
      resolver.next();
      return;
    }

    await router.replaceAll([const HomeRoute()]);
    resolver.next(false);
  }
}

class _LanguageSelectionGuard extends AutoRouteGuard {
  @override
  Future<void> onNavigation(
    NavigationResolver resolver,
    StackRouter router,
  ) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      resolver.next(false);
      return;
    }

    final selection = await LanguagePreferenceService(
      getIt<AppPrefs>(),
    ).restoreForUser(user.uid);
    if (selection != null) {
      resolver.next();
      return;
    }

    await router.replaceAll([const LangChoiceRoute()]);
    resolver.next(false);
  }
}

class _FirebaseAuthGuard extends AutoRouteGuard {
  @override
  Future<void> onNavigation(
    NavigationResolver resolver,
    StackRouter router,
  ) async {
    final auth = FirebaseAuth.instance;
    final user = auth.currentUser ?? await auth.authStateChanges().first;

    if (user != null) {
      resolver.next();
      return;
    }

    await router.replaceAll([const SplashRoute()]);
    resolver.next(false);
  }
}
