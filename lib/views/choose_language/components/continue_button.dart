// Dart imports:
import 'dart:async';

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:auto_route/auto_route.dart';
import 'package:provider/provider.dart';

// Project imports:
import 'package:words625/application/course_provider.dart';
import 'package:words625/application/language_provider.dart';
import 'package:words625/routing/routing.gr.dart';

class ContinueButton extends StatelessWidget {
  const ContinueButton({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer2<LanguageProvider, CourseProvider>(
      builder: (context, languageState, courseState, child) {
        return SizedBox(
          width: double.infinity,
          child: FilledButton(
            onPressed: languageState.canConfirmSelection
                ? () async {
                    final canReturn = context.router.canPop();
                    // Local preferences only; the account sync runs on its own.
                    await languageState.cacheLanguage();
                    // Loaded behind the transition, not before it. Waiting here
                    // left the button dead for the whole download, and the path
                    // has its own loader for the moment it takes.
                    unawaited(
                      courseState.getCourses(languageState.selectedLanguage),
                    );
                    if (!context.mounted) return;
                    if (canReturn) {
                      context.router.back();
                    } else {
                      await context.router.replaceAll([const HomeRoute()]);
                    }
                  }
                : null,
            child: const Text('Continue'),
          ),
        );
      },
    );
  }
}
