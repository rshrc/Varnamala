// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:auto_route/auto_route.dart';
import 'package:words625/routing/leave_page.dart';
import 'package:words625/views/app_motion.dart';

// Project imports:
import 'package:words625/views/theme.dart';

@RoutePage(name: 'OnboardingRoute')
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({Key? key}) : super(key: key);

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  static const List<_OnboardingPageData> _pages = [
    _OnboardingPageData(
      eyebrow: 'MEET VARNAMALA',
      title: 'A language app built for everyone',
      description:
          'Varnamala is an open-source Flutter app for Android, iOS, and the web. Learn with short lessons that fit into your day.',
      icon: Icons.auto_stories_rounded,
    ),
    _OnboardingPageData(
      eyebrow: 'MORE THAN FLASH CARDS',
      title: 'Read, write, listen, and play',
      description:
          'Build everyday vocabulary, practise native scripts, play learning games, follow your progress, and learn alongside a community.',
      icon: Icons.draw_rounded,
    ),
    _OnboardingPageData(
      eyebrow: 'WHY VARNAMALA?',
      title: 'Languages deserve better',
      description:
          'Learn languages for free. Practise at your own pace, with no hearts to lose or energy to refill.',
      icon: Icons.volunteer_activism_rounded,
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _goToPage(int page) {
    if (MediaQuery.disableAnimationsOf(context)) {
      _pageController.jumpToPage(page);
      return;
    }
    _pageController.animateToPage(
      page,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isLastPage = _currentPage == _pages.length - 1;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
              child: Row(
                children: [
                  SizedBox(
                    width: 72,
                    child: Center(
                      child: IconButton(
                        onPressed: () => context.router.leave(),
                        tooltip: 'Close tour',
                        icon: const Icon(Icons.close_rounded),
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      'Varnamala',
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: context.appAccent,
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 72,
                    child: !isLastPage
                        ? TextButton(
                            onPressed: () => _goToPage(_pages.length - 1),
                            child: const Text('Skip'),
                          )
                        : null,
                  ),
                ],
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: _pages.length,
                onPageChanged: (index) => setState(() => _currentPage = index),
                itemBuilder: (context, index) =>
                    _TourPage(data: _pages[index], index: index),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 28),
              child: Column(
                children: [
                  Semantics(
                    label: 'Tour page ${_currentPage + 1} of ${_pages.length}',
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(
                        _pages.length,
                        (index) => AnimatedContainer(
                          duration: MediaQuery.disableAnimationsOf(context)
                              ? Duration.zero
                              : const Duration(milliseconds: 250),
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          height: 8,
                          width: _currentPage == index ? 28 : 8,
                          decoration: BoxDecoration(
                            color: _currentPage == index
                                ? context.appAccent
                                : context.appBorder,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: isLastPage
                          ? () => context.router.leave()
                          : () => _goToPage(_currentPage + 1),
                      iconAlignment: IconAlignment.end,
                      icon: Icon(
                        isLastPage
                            ? Icons.login_rounded
                            : Icons.arrow_forward_rounded,
                      ),
                      label: Text(isLastPage ? 'Back to sign in' : 'Next'),
                    ),
                  ),
                  if (_currentPage > 0 && !isLastPage)
                    TextButton(
                      onPressed: () => _goToPage(_currentPage - 1),
                      child: const Text('Back'),
                    )
                  else
                    const SizedBox(height: 48),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TourPage extends StatelessWidget {
  final _OnboardingPageData data;
  final int index;

  const _TourPage({required this.data, required this.index});

  @override
  Widget build(BuildContext context) {
    // Each page keeps its own accent, but taken from the active palette so
    // the tour matches the theme the learner chose.
    final accent = VarnamalaTheme.adaptiveAccent(
      context,
      [context.appAccent, context.appInfo, context.appViolet][index % 3],
    );
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(32, 20, 32, 20),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight - 40),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 148,
                height: 148,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.14),
                  shape: BoxShape.circle,
                  border: Border.all(color: accent.withValues(alpha: 0.34)),
                ),
                child: Icon(data.icon, size: 70, color: accent),
              ).emphasize(context),
              const SizedBox(height: 36),
              Text(
                data.eyebrow,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: accent,
                  letterSpacing: 1.4,
                ),
              ).arrive(context),
              const SizedBox(height: 10),
              Text(
                data.title,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineMedium,
              ).arrive(context, delayMs: 40),
              const SizedBox(height: 16),
              Text(
                data.description,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: context.appTextSecondary,
                  height: 1.5,
                ),
              ).arrive(context, delayMs: 80),
            ],
          ),
        ),
      ),
    );
  }
}

class _OnboardingPageData {
  final String eyebrow;
  final String title;
  final String description;
  final IconData icon;
  const _OnboardingPageData({
    required this.eyebrow,
    required this.title,
    required this.description,
    required this.icon,
  });
}
