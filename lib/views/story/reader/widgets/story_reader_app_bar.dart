import 'package:flutter/material.dart';
import 'package:words625/views/widgets/app_back_button.dart';
import 'package:words625/courses/story.dart';
import 'package:words625/views/story/reader/story_reader_controller.dart';
import 'package:words625/views/story/reader/widgets/story_episode_caption.dart';
import 'package:words625/views/story/reader/widgets/story_reading_settings.dart';

/// Which episode this is, how fast it plays, and the reading settings.
class StoryReaderAppBar extends StatelessWidget implements PreferredSizeWidget {
  const StoryReaderAppBar({super.key, required this.controller});

  final StoryReaderController controller;

  @override
  Size get preferredSize => const Size.fromHeight(60);

  /// `1×`, `0.85×`, `0.7×`.
  static String _speedLabel(double speed) =>
      '${speed == speed.roundToDouble() ? speed.round() : speed}×';

  @override
  Widget build(BuildContext context) {
    final scene = controller.story.scene;
    final title = controller.story.telling.strings['${scene.id}.title'];
    return AppBar(
      leading: const AppBackButton(),
      toolbarHeight: 60,
      centerTitle: true,
      title: StoryEpisodeCaption(
        title: title == null ? 'Katha' : controller.spelling.show(title.roman),
        series: StoryCatalogue.byId(scene.series),
        episode: scene.id,
      ),
      actions: [
        Tooltip(
          message: 'Speed: tap to change',
          child: TextButton(
            onPressed: controller.cycleSpeed,
            style: TextButton.styleFrom(
              minimumSize: const Size(48, 40),
              padding: const EdgeInsets.symmetric(horizontal: 8),
              shape: const StadiumBorder(),
              backgroundColor: controller.speed < 1
                  ? Theme.of(context).colorScheme.primaryContainer
                  : null,
            ),
            child: Text(_speedLabel(controller.speed)),
          ),
        ),
        IconButton(
          tooltip: 'Reading settings',
          icon: const Icon(Icons.tune_rounded),
          onPressed: () => showStoryReadingSettings(context, controller),
        ),
        const SizedBox(width: 4),
      ],
    );
  }
}
