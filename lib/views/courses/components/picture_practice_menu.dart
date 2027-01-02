import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

import 'package:words625/application/lesson/interactive_course_progress.dart';
import 'package:words625/core/enums.dart';
import 'package:words625/courses/picture_practice.dart';
import 'package:words625/domain/course/course.dart';
import 'package:words625/routing/routing.gr.dart';
import 'package:words625/views/courses/components/course_practice_picker.dart';
import 'package:words625/views/theme.dart';

class PicturePracticeMenu extends StatefulWidget {
  const PicturePracticeMenu({required this.language, super.key});

  final TargetLanguage language;

  @override
  State<PicturePracticeMenu> createState() => _PicturePracticeMenuState();
}

class _PicturePracticeMenuState extends State<PicturePracticeMenu> {
  late Future<List<Course>> _courses = _load();

  Future<List<Course>> _load() => Future.wait([
    if (PicturePractice.offeredIn(widget.language))
      for (final module in PicturePractice.values) module.load(widget.language),
  ]);

  @override
  void didUpdateWidget(PicturePracticeMenu oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.language != oldWidget.language) _courses = _load();
  }

  Future<void> _open(Course course, bool replay) async {
    final selection = replay
        ? await showCoursePracticePicker(context, course)
        : null;
    if (!mounted ||
        (replay && selection == null) ||
        course.language != widget.language.name) {
      return;
    }
    await context.router.push(
      LessonRoute(
        course: course,
        isReplay: replay,
        unitIndex: selection?.unitIndex,
        stageIndex: selection?.stageIndex,
      ),
    );
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<List<Course>>(
    future: _courses,
    builder: (context, snapshot) {
      if (snapshot.hasError) {
        return TextButton.icon(
          onPressed: () => setState(() => _courses = _load()),
          icon: const Icon(Icons.refresh),
          label: const Text('Retry picture practice'),
        );
      }
      if (snapshot.connectionState != ConnectionState.done ||
          snapshot.requireData.isEmpty) {
        return const SizedBox.shrink();
      }
      return Padding(
        padding: const EdgeInsets.only(bottom: 18),
        child: Column(
          children: [
            Text(
              'Optional picture practice',
              style: Theme.of(context).textTheme.labelMedium,
            ),
            const SizedBox(height: 6),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              runSpacing: 6,
              children: [
                for (final (index, course) in snapshot.requireData.indexed)
                  _button(PicturePractice.values[index], course),
              ],
            ),
          ],
        ),
      );
    },
  );

  Widget _button(PicturePractice module, Course course) {
    final progress = const InteractiveCourseProgress().read(course);
    final colour = module == PicturePractice.colours;
    final accent = context.appAccent;
    return OutlinedButton.icon(
      style: OutlinedButton.styleFrom(
        backgroundColor: context.appTint(accent),
        foregroundColor: context.appTextPrimary,
        side: BorderSide(color: context.appBorder),
        minimumSize: const Size(0, 48),
        padding: const EdgeInsets.symmetric(horizontal: 12),
      ),
      icon: Icon(
        progress.isComplete
            ? Icons.check_circle_rounded
            : colour
            ? Icons.palette_rounded
            : Icons.numbers_rounded,
        color: accent,
        size: 20,
      ),
      label: Text(
        '${colour ? "Colours" : "Numbers"}  ${progress.completedPlayableLessons}/${progress.totalPlayableLessons}',
      ),
      onPressed: () => _open(course, progress.isComplete),
    );
  }
}
