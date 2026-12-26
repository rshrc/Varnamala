import 'package:auto_route/auto_route.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:words625/di/injection.dart';
import 'package:words625/routing/routing.gr.dart';
import 'package:words625/service/demo_lesson_service.dart';
import 'package:words625/service/language_preference_service.dart';
import 'package:words625/service/locator.dart';

import 'components/illustrated_welcome.dart';

@RoutePage()
class SplashPage extends StatefulWidget {
  const SplashPage({Key? key}) : super(key: key);

  @override
  State<StatefulWidget> createState() {
    return _SplashPageState();
  }
}

class _SplashPageState extends State<SplashPage> {
  final DemoLessonService _demoService = DemoLessonService();
  bool _loadingDemo = false;

  @override
  void initState() {
    super.initState();
    _checkAuthStatus();
  }

  Future<void> _checkAuthStatus() async {
    final auth = FirebaseAuth.instance;
    final user = auth.currentUser ?? await auth.authStateChanges().first;

    if (user != null && mounted) {
      final selection = await LanguagePreferenceService(
        getIt<AppPrefs>(),
      ).restoreForUser(user.uid);
      if (!mounted) return;
      if (selection == null) {
        await context.router.replace(const LangChoiceRoute());
      } else {
        await context.router.replace(const HomeRoute());
      }
    }
  }

  void _openIntroduction() {
    context.router.push(const OnboardingRoute());
  }

  void _openInteractiveLab() {
    context.router.push(const InteractiveLessonDemoRoute());
  }

  Future<void> _openDemo() async {
    if (_loadingDemo) return;
    setState(() => _loadingDemo = true);
    try {
      final question = await _demoService.loadRandomQuestion();
      await _demoService.recordStart();
      if (!mounted) return;
      await context.router.push(
        DemoLessonRoute(initialQuestion: question, service: _demoService),
      );
      if (mounted) setState(() {});
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not open the demo. Try again.')),
        );
      }
    } finally {
      if (mounted) setState(() => _loadingDemo = false);
    }
  }

  @override
  Widget build(BuildContext context) => IllustratedWelcome(
    onDemo: _loadingDemo ? null : _openDemo,
    onAbout: _openIntroduction,
    onLab: kDebugMode ? _openInteractiveLab : null,
  );
}
