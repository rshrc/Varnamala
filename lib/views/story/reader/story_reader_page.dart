import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:words625/views/widgets/app_back_button.dart';
import 'package:words625/courses/story.dart';
import 'package:words625/views/story/reader/story_reader_controller.dart';
import 'package:words625/views/story/reader/story_reader_view.dart';

/// An episode of a story, read panel by panel in one language.
///
/// `/story` reads s1e01 in Kannada; `?lang=hi&episode=s1e02` reads
/// episode 2 in Hindi.
@RoutePage()
class StoryReaderPage extends StatelessWidget {
  const StoryReaderPage({
    super.key,
    @QueryParam('lang') this.lang = 'kn',
    @QueryParam('episode') this.episode = 's1e01',
    @QueryParam('line') this.line = 0,
  });

  final String lang;
  final String episode;

  /// The line to pick up from, counting from 0: set by "Continue watching".
  final int line;

  /// Keyed by telling and episode. auto_route keys a page by its route name,
  /// not its query, so moving to the next episode hands this same page new
  /// parameters; the key makes it start over rather than keep the old story.
  @override
  Widget build(BuildContext context) => _StoryReaderLoader(
    key: ValueKey('$lang/$episode'),
    lang: lang,
    episode: episode,
    line: line,
  );
}

/// Loads the episode, then holds its [StoryReaderController] for as long as
/// the page is open.
class _StoryReaderLoader extends StatefulWidget {
  const _StoryReaderLoader({
    super.key,
    required this.lang,
    required this.episode,
    required this.line,
  });

  final String lang;
  final String episode;
  final int line;

  @override
  State<_StoryReaderLoader> createState() => _StoryReaderLoaderState();
}

class _StoryReaderLoaderState extends State<_StoryReaderLoader> {
  late final Future<StoryEpisode> _story = StoryRepository().load(
    series: StoryCatalogue.forTelling(widget.lang).id,
    episode: widget.episode,
    lang: widget.lang,
  );
  StoryReaderController? _controller;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _controller?.reducedMotion = MediaQuery.disableAnimationsOf(context);
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  StoryReaderController _controllerFor(StoryEpisode story) =>
      _controller ??= StoryReaderController(
        story: story,
        reducedMotion: MediaQuery.disableAnimationsOf(context),
        resumeAt: widget.line,
      );

  @override
  Widget build(BuildContext context) => FutureBuilder(
    future: _story,
    builder: (context, snapshot) {
      if (snapshot.hasError) {
        return Scaffold(
          appBar: AppBar(
            leading: const AppBackButton(),
            title: const Text('Katha'),
          ),
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text('Could not load this story.\n${snapshot.error}'),
            ),
          ),
        );
      }
      final story = snapshot.data;
      if (story == null) {
        return Scaffold(
          appBar: AppBar(leading: const AppBackButton()),
          body: const Center(child: CircularProgressIndicator()),
        );
      }
      return StoryReaderView(controller: _controllerFor(story));
    },
  );
}
