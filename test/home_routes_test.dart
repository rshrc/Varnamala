import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:words625/routing/routing.dart';
import 'package:words625/routing/routing.gr.dart';
import 'package:words625/views/home/components/home_destinations.dart';
import 'package:words625/views/widgets/app_back_button.dart';

/// A stand-in for home and for one page that opens over it.
RootStackRouter _router() => RootStackRouter.build(
  routes: [
    NamedRouteDef(
      name: HomeRoute.name,
      path: '/home',
      builder: (_, _) => const Scaffold(body: Text('Home')),
    ),
    NamedRouteDef(
      name: SettingsRoute.name,
      path: '/settings',
      builder: (_, _) => Scaffold(
        appBar: AppBar(leading: const AppBackButton()),
        body: const Text('Settings'),
      ),
    ),
  ],
);

Future<RootStackRouter> _open(WidgetTester tester, String address) async {
  final router = _router();
  await tester.pumpWidget(
    MaterialApp.router(
      routerConfig: router.config(
        deepLinkBuilder: (_) => DeepLink.path(address),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return router;
}

void main() {
  /// The page an address opens, then the tab inside it.
  List<String> opens(String address) {
    final page = AppRouter().matcher
        .match(address, includePrefixMatches: false)!
        .single;
    return [page.name, for (final tab in page.children ?? const []) tab.name];
  }

  test('every tab has an address of its own', () {
    expect(opens('/home'), [HomeRoute.name, LearnRoute.name]);
    for (final (address, tab) in [
      ('learn', HomeDestination.learn),
      ('stories', HomeDestination.stories),
      ('profile', HomeDestination.profile),
      ('leagues', HomeDestination.leagues),
      ('practice', HomeDestination.practice),
    ]) {
      expect(opens('/home/$address'), [HomeRoute.name, tab.route.routeName]);
    }
  });

  test('old and unknown addresses still lead somewhere', () {
    expect(opens('/script'), [ScriptRoute.name]);
    expect(opens('/home/script'), [ScriptRoute.name]);
    expect(opens('/home-route').first, HomeRoute.name);
    expect(opens('/nowhere'), [SplashRoute.name]);
    for (final (old, page) in [
      ('/lang-choice-route', LangChoiceRoute.name),
      ('/login-route', LoginRoute.name),
      ('/settings-route', SettingsRoute.name),
      ('/match-words-route', MatchWordsRoute.name),
      ('/activity-feed-route', ActivityFeedRoute.name),
    ]) {
      expect(opens(old), [page], reason: old);
    }
  });

  test('no address says "route"', () {
    // AutoRoute names a page without a path after its class, which put
    // /lang-choice-route in the address bar. Every page names its own.
    Iterable<AutoRoute> pages(List<AutoRoute> routes) => routes.expand(
      (route) => [
        if (route is! RedirectRoute) route,
        ...pages(route.children ?? const []),
      ],
    );
    for (final route in pages(AppRouter().routes)) {
      expect(route.path, isNot(contains('route')), reason: route.name);
    }
    expect(opens('/choose-language'), [LangChoiceRoute.name]);
    expect(opens('/sign-in'), [LoginRoute.name]);
  });

  testWidgets('back returns to the page underneath', (tester) async {
    final router = await _open(tester, '/home');
    router.push(const SettingsRoute());
    await tester.pumpAndSettle();

    await tester.tap(find.byType(AppBackButton));
    await tester.pumpAndSettle();

    expect(find.text('Home'), findsOneWidget);
    expect(router.stack, hasLength(1));
  });

  testWidgets('back goes home when the page was opened from a link', (
    tester,
  ) async {
    final router = await _open(tester, '/settings');
    expect(router.canPop(), isFalse);

    await tester.tap(find.byType(AppBackButton));
    await tester.pumpAndSettle();

    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Settings'), findsNothing);
  });
}
