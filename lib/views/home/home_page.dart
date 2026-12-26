// Flutter imports:
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

// Package imports:
import 'package:auto_route/auto_route.dart';
import 'package:provider/provider.dart';

// Project imports:
import 'package:words625/application/game_provider.dart';
import 'package:words625/application/gems_provider.dart';
import 'package:words625/application/hearts_provider.dart';
import 'package:words625/application/identity_provider.dart';
import 'package:words625/application/language_provider.dart';
import 'package:words625/core/responsive.dart';
import 'package:words625/routing/routing.gr.dart';
import 'package:words625/views/home/components/components.dart';
import 'package:words625/views/home/components/home_destinations.dart';
import 'package:words625/views/home/components/side_navigator.dart';
import 'package:words625/views/theme.dart';

@RoutePage()
class HomePage extends StatefulWidget {
  const HomePage({Key? key}) : super(key: key);

  @override
  State<StatefulWidget> createState() {
    return _HomePageState();
  }
}

class _HomePageState extends State<HomePage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      initSession();
    });
  }

  initSession() async {
    context.read<LanguageProvider>().initLanguage();
    final gameProvider = context.read<GameProvider>();
    final heartsProvider = context.read<HeartsProvider>();
    final gemsProvider = context.read<GemsProvider>();

    await gameProvider.ensureUserGameFields();
    // Gives accounts made before handles existed one of their own.
    await context.read<IdentityProvider>().ensureHandle();
    await gemsProvider.ensureGemsInitialized();
    await heartsProvider.ensureHeartsInitialized();
    await heartsProvider.refillHeart();
    final streakResult = await gameProvider.checkStreakOnAppOpen();

    if (!mounted) return;
    if (streakResult == StreakCheckResult.broken) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Your streak was broken. Start again today.',
            // The SnackBar theme's text colour is derived for the default
            // surface; overriding the fill without the foreground leaves the
            // message unreadable on it.
            style: TextStyle(color: context.appOn(context.appDanger)),
          ),
          backgroundColor: context.appDanger,
        ),
      );
    } else if (streakResult == StreakCheckResult.freezeConsumed) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Streak Freeze protected your streak.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AutoTabsRouter(
      routes: [
        for (final destination in HomeDestination.values) destination.route,
      ],
      // Going back from any other tab lands on Learn before it leaves the app.
      homeIndex: HomeDestination.learn.index,
      // Fading in from an empty page would blink on every tab.
      duration: Duration.zero,
      builder: (context, tab) {
        final tabs = AutoTabsRouter.of(context);
        final current = HomeDestination.values[tabs.activeIndex];
        final onLearn = current == HomeDestination.learn;
        // Wide windows put navigation down the side, where it is near the
        // pointer and does not stretch across space it has no use for.
        final useSideNavigation = context.breakpoint.hasSideNavigation;

        return Scaffold(
          backgroundColor: onLearn
              ? Theme.of(context).scaffoldBackgroundColor
              : context.appSurface,
          // Both bars always stay: they are the only way off a tab.
          appBar: current.appBar,
          bottomNavigationBar: useSideNavigation
              ? null
              : BottomNavigator(
                  currentIndex: tabs.activeIndex,
                  onPress: tabs.setActiveIndex,
                ),
          body: useSideNavigation
              ? Row(
                  children: [
                    SideNavigator(
                      currentIndex: tabs.activeIndex,
                      onPress: tabs.setActiveIndex,
                      onOpenFlashcards: _openFlashcards,
                      onOpenSettings: _openSettings,
                    ),
                    Expanded(child: tab),
                  ],
                )
              : tab,
          floatingActionButton: onLearn && kDebugMode
              ? FloatingActionButton.extended(
                  onPressed: _showDebugTools,
                  label: const Text('Debug lab'),
                  icon: const Icon(Icons.science_rounded),
                  backgroundColor: context.appAccent,
                )
              : null,
        );
      },
    );
  }

  void _openFlashcards() {
    context.router.push(
      FlashcardsRoute(
        language: context.read<LanguageProvider>().selectedLanguage,
      ),
    );
  }

  void _openSettings() {
    context.router.push(const SettingsRoute());
  }

  void _showDebugTools() {
    showModalBottomSheet<void>(
      context: context,
      constraints: kSheetConstraints,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: Icon(Icons.extension_rounded, color: context.appInfo),
                title: const Text('Interactive lesson sample'),
                subtitle: const Text(
                  'Word banks, sequencing, blanks, guessing, and retries',
                ),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () async {
                  await context.router.maybePop();
                  if (mounted) {
                    await context.router.push(
                      const InteractiveLessonDemoRoute(),
                    );
                  }
                },
              ),
              ListTile(
                leading: Icon(
                  Icons.emoji_events_rounded,
                  color: context.appWarning,
                ),
                title: const Text('League lab'),
                subtitle: const Text(
                  'Invented learners, so the climb can be demonstrated',
                ),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () async {
                  await context.router.maybePop();
                  if (mounted) {
                    await context.router.push(LeagueDemoRoute());
                  }
                },
              ),
              ListTile(
                leading: Icon(
                  Icons.view_carousel_rounded,
                  color: context.appViolet,
                ),
                title: const Text('Onboarding sample'),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () async {
                  await context.router.maybePop();
                  if (mounted) {
                    await context.router.push(const OnboardingRoute());
                  }
                },
              ),
              ListTile(
                leading: Icon(
                  Icons.auto_stories_rounded,
                  color: context.appInfo,
                ),
                title: const Text('Katha: one panel'),
                subtitle: const Text('The auto haggle, read in Kannada'),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () async {
                  await context.router.maybePop();
                  if (mounted) {
                    await context.router.push(StoryReaderRoute());
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
