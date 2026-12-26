import 'package:flutter/material.dart';
import 'package:words625/core/responsive.dart';
import 'package:words625/views/story/reader/story_reader_controller.dart';
import 'package:words625/views/story/reader/widgets/story_end_card.dart';
import 'package:words625/views/story/reader/widgets/story_listen_hint.dart';
import 'package:words625/views/story/reader/widgets/story_reader_app_bar.dart';
import 'package:words625/views/story/reader/widgets/story_reader_controls.dart';
import 'package:words625/views/story/reader/widgets/story_scene_view.dart';
import 'package:words625/views/story/reader/widgets/story_transcript.dart';

/// The reader's screen: how far in we are, the picture, the lines under it,
/// the controls.
class StoryReaderView extends StatelessWidget {
  const StoryReaderView({super.key, required this.controller});

  final StoryReaderController controller;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: controller,
    builder: (context, _) => Scaffold(
      appBar: StoryReaderAppBar(controller: controller),
      body: SafeArea(
        top: false,
        child: ContentBounds(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(0, 6, 0, 12),
                  child: LinearProgressIndicator(
                    value: (controller.index + 1) / controller.beats.length,
                    minHeight: 10,
                    semanticsLabel: 'Story progress',
                  ),
                ),
                StorySceneView(controller: controller),
                Expanded(
                  child: controller.pictureOnly
                      ? const StoryListenHint()
                      : StoryTranscript(controller: controller),
                ),
                if (controller.finished)
                  StoryEndCard(hasNext: controller.nextEpisode != null),
                StoryReaderControls(controller: controller),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
