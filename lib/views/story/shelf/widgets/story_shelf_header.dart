import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:words625/core/enums.dart';
import 'package:words625/core/extensions.dart';
import 'package:words625/courses/story.dart';
import 'package:words625/views/story/shelf/widgets/story_info_sheet.dart';
import 'package:words625/views/theme.dart';
import 'package:words625/views/widgets/scene_panel.dart';

class StoryShelfHeader extends StatelessWidget {
  const StoryShelfHeader({
    super.key,
    required this.series,
    required this.language,
  });

  final StorySeries series;
  final TargetLanguage? language;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final told = language?.name.toTitleCase;
    return ScenePanel(
      art: SvgPicture.asset(
        'assets/images/scene_auto.svg',
        excludeFromSemantics: true,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(series.title, style: text.headlineSmall),
          const SizedBox(height: 4),
          Text(series.blurb(told ?? 'the language'), style: text.bodyMedium),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            key: const ValueKey('story-info'),
            style: compactButton,
            onPressed: () => showStoryInfoSheet(context),
            icon: const Icon(Icons.info_outline_rounded, size: 18),
            label: const Text('How it works'),
          ),
        ],
      ),
    );
  }
}
