import 'package:flutter/material.dart';
import 'package:words625/core/enums.dart';
import 'package:words625/core/language_info.dart';
import 'package:words625/core/responsive.dart';
import 'package:words625/views/theme.dart';
import 'package:words625/views/widgets/maya.dart';

/// Shown when a language's content could not be read, so the learner is told
/// what happened instead of being quietly handed a different language.
class CourseUnavailableNotice extends StatelessWidget {
  const CourseUnavailableNotice({required this.language, super.key});

  final TargetLanguage language;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40),
        // Centred prose across a whole desktop window is unreadable, so the
        // notice keeps to a column the way the path above it does.
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: ContentWidth.path),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.hourglass_empty_rounded,
                size: 44,
                color: context.appInfo,
              ),
              const SizedBox(height: 16),
              Text(
                '${languageInfo(language).englishName} is not ready yet',
                textAlign: TextAlign.center,
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              Text(
                'Its lessons are still being written. Pick another language for now.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: context.appTextSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class CourseLoadingIndicator extends StatelessWidget {
  const CourseLoadingIndicator({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Flexible(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Maya('weights', size: 140),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: 124,
          child: LinearProgressIndicator(
            minHeight: 6,
            borderRadius: BorderRadius.circular(8),
            color: context.appAccent,
            value: MediaQuery.disableAnimationsOf(context) ? 0.4 : null,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Loading courses...',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: context.appTextSecondary,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
