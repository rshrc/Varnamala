import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:streaming_shared_preferences/streaming_shared_preferences.dart';
import 'package:words625/application/game_provider.dart';
import 'package:words625/application/gems_provider.dart';
import 'package:words625/application/language_provider.dart';
import 'package:words625/core/shared_latest.dart';
import 'package:words625/di/injection.dart';
import 'package:words625/routing/routing.gr.dart';
import 'package:words625/service/locator.dart';
import 'package:words625/views/home/components/shop_app_bar.dart';
import 'package:words625/views/shop/shop_screen.dart';
import 'package:words625/views/theme_palette.dart';
import 'package:words625/views/widgets/app_back_button.dart';

class _Stats extends Fake with ChangeNotifier implements GameProvider {
  @override
  Stream<Map<String, dynamic>> getUserGameStateStream() => Stream.value({});

  @override
  Map<String, dynamic>? get latestGameState => null;
}

class _Gems extends Fake with ChangeNotifier implements GemsProvider {
  @override
  Stream<int> getGemsStream() => gems.stream;

  @override
  late final SharedLatest<int> gems = SharedLatest(() => Stream.value(12));
}

void main() {
  testWidgets('Practice opens Script, writing and back via AutoRoute', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    debugResetStreamingSharedPreferencesInstance();
    final prefs = AppPrefs(await StreamingSharedPreferences.instance);
    getIt.registerSingleton<AppPrefs>(prefs);
    addTearDown(() => getIt.unregister<AppPrefs>());
    final router = RootStackRouter.build(
      routes: [
        NamedRouteDef(
          name: HomeRoute.name,
          path: '/',
          builder: (_, _) =>
              const Scaffold(appBar: ShopAppBar(), body: ShopPage()),
        ),
        AutoRoute(page: ScriptRoute.page, path: '/script'),
        AutoRoute(page: VowelAndConsonantLearningRoute.page),
      ],
    );
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<GameProvider>(create: (_) => _Stats()),
          ChangeNotifierProvider<GemsProvider>(create: (_) => _Gems()),
          ChangeNotifierProvider(create: (_) => LanguageProvider(prefs)),
        ],
        child: MaterialApp.router(
          theme: buildAppTheme(appPalettes.first, Brightness.light),
          routerConfig: router.config(),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: true),
            child: child!,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    Future<void> tap(Finder finder) async {
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    await tap(find.text('Script practice'));
    expect(router.currentPath, '/script');
    await tap(find.text('ಅ'));
    await tap(find.text('Write it'));
    expect(find.text('Stroke 1 of 1'), findsOneWidget);
    await tap(find.byTooltip('Close'));
    await tap(find.byType(AppBackButton));
    expect(find.text('Script practice'), findsOneWidget);
    expect(find.text('Flashcard review'), findsOneWidget);
    expect(router.stack, hasLength(1));
  });
}
