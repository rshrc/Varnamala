import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:words625/core/responsive.dart';
import 'package:words625/domain/story.dart';
import 'package:words625/views/story/reader/story_reader_controller.dart';

/// How the words are shown, and where to report a wrong one.
Future<void> showStoryReadingSettings(
  BuildContext context,
  StoryReaderController controller,
) => showModalBottomSheet<void>(
  context: context,
  constraints: kSheetConstraints,
  showDragHandle: true,
  isScrollControlled: true,
  builder: (context) => StoryReadingSettings(controller: controller),
);

class StoryReadingSettings extends StatelessWidget {
  const StoryReadingSettings({super.key, required this.controller});

  final StoryReaderController controller;

  @override
  Widget build(BuildContext context) => SafeArea(
    child: SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 16),
      child: ListenableBuilder(
        listenable: controller,
        builder: (context, _) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Text(
                'Reading settings',
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            SwitchListTile(
              secondary: const Icon(Icons.translate_rounded),
              title: const Text('English under each line'),
              value: controller.translations,
              onChanged: (_) => controller.toggleTranslations(),
            ),
            if (controller.canChangeSpelling)
              SwitchListTile(
                secondary: const Icon(Icons.text_fields_rounded),
                title: const Text('Exact spelling'),
                subtitle: const Text('Capitals mark the curled-tongue sounds'),
                value: controller.spelling == StorySpelling.precise,
                onChanged: (_) => controller.toggleSpelling(),
              ),
            SwitchListTile(
              secondary: const Icon(Icons.hearing_rounded),
              title: const Text('Just listen'),
              subtitle: const Text('Hide the words'),
              value: controller.pictureOnly,
              onChanged: (_) => controller.togglePictureOnly(),
            ),
            if (controller.story.telling.isBeta)
              ListTile(
                leading: const Icon(Icons.flag_rounded),
                title: const Text('Report a mistake'),
                subtitle: const Text('This telling is still in beta'),
                trailing: const Icon(Icons.open_in_new_rounded, size: 20),
                onTap: () => launchUrl(
                  controller.mistakeReport,
                  mode: LaunchMode.externalApplication,
                ),
              ),
          ],
        ),
      ),
    ),
  );
}
