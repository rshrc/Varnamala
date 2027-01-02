import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:words625/courses/story.dart';
import 'package:words625/domain/story.dart';
import 'package:words625/views/story/reader/story_reader_controller.dart';
import 'package:words625/views/story/reader/widgets/story_reader_app_bar.dart';
import 'package:words625/views/story/reader/widgets/story_reader_controls.dart';
import 'package:words625/views/theme.dart';

/// Only what the bar and the buttons read; no audio, no picture.
class _Reader extends ChangeNotifier implements StoryReaderController {
  _Reader(this.story, {this.finished = false});

  @override
  final StoryEpisode story;
  @override
  final bool finished;
  @override
  bool get started => true;
  @override
  bool get resuming => false;
  @override
  bool get atLastLine => false;
  @override
  bool get autoplay => true;
  @override
  int get index => 3;
  @override
  double get speed => 0.85;
  @override
  bool get translations => true;
  @override
  bool get pictureOnly => false;
  @override
  StorySpelling get spelling => StorySpelling.casual;
  @override
  bool get canChangeSpelling => true;
  @override
  String? get nextEpisode => 's2e02';

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  for (final finished in [false, true]) {
    testWidgets('the reader fits a small phone, finished: $finished', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final story = await tester.runAsync(
        () => StoryRepository().load(
          series: StoryCatalogue.forTelling('kn').id,
          episode: 's2e01',
          lang: 'kn',
        ),
      );
      final reader = _Reader(story!, finished: finished);
      addTearDown(reader.dispose);

      await tester.pumpWidget(
        MaterialApp(
          theme: VarnamalaTheme.lightTheme,
          home: Scaffold(
            appBar: StoryReaderAppBar(controller: reader),
            bottomNavigationBar: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: StoryReaderControls(controller: reader),
            ),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      expect(find.text('amma'), findsOneWidget);
      expect(find.text('Season 2 · Episode 1'), findsOneWidget);
      expect(
        find.text(finished ? 'Next episode' : 'Next').hitTestable(),
        findsOneWidget,
      );

      await tester.tap(find.byTooltip('Reading settings'));
      await tester.pumpAndSettle();
      expect(find.text('English under each line'), findsOneWidget);
      expect(find.text('Just listen'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
