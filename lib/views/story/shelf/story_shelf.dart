import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:words625/application/language_provider.dart';
import 'package:words625/core/enums.dart';
import 'package:words625/core/responsive.dart';
import 'package:words625/di/injection.dart';
import 'package:words625/courses/story.dart';
import 'package:words625/domain/story.dart';
import 'package:words625/routing/routing.gr.dart';
import 'package:words625/views/story/shelf/story_shelf_search.dart';
import 'package:words625/views/story/shelf/widgets/story_continue_card.dart';
import 'package:words625/views/story/shelf/widgets/story_not_told_yet.dart';
import 'package:words625/views/story/shelf/widgets/story_search_field.dart';
import 'package:words625/views/story/shelf/widgets/story_season_list.dart';
import 'package:words625/views/story/shelf/widgets/story_shelf_header.dart';

/// What the shelf shows for one telling: each episode's card details, and
/// their search text, prepared once.
typedef _Shelf = ({
  Map<String, StoryShelfEntry> episodes,
  StoryShelfSearch search,
});

/// The Stories tab: the series told in the learner's language (Dev in the
/// City for Kannada and Hindi, Riya in Chennai for Tamil), every season.
///
/// A language with no tellings yet says so and offers the ones that exist,
/// rather than showing an empty shelf.
///
/// Reads one small index per telling (`shelf.<lang>.json`), not the episodes
/// themselves: an episode is loaded when it is opened.
@RoutePage(name: 'StoriesRoute')
class StoryShelf extends StatefulWidget {
  const StoryShelf({super.key});

  @override
  State<StoryShelf> createState() => _StoryShelfState();
}

class _StoryShelfState extends State<StoryShelf> {
  final _repository = StoryRepository();
  final Map<String, Future<_Shelf>> _shelves = {};

  /// A telling picked here when the learner's own language has none.
  String? _chosen;

  final _search = TextEditingController();

  /// The folded query. A notifier rather than state, so typing rebuilds the
  /// episode lists and not the header above them.
  final _query = ValueNotifier('');

  /// Where the learner is in each story; absent in tests that do not set it
  /// up, which then show no progress.
  final StoryProgressStore? _progress = getIt.isRegistered<StoryProgressStore>()
      ? getIt<StoryProgressStore>()
      : null;

  @override
  void dispose() {
    _search.dispose();
    _query.dispose();
    super.dispose();
  }

  Future<_Shelf> _shelf(String lang) => _shelves[lang] ??= () async {
    final series = StoryCatalogue.forTelling(lang);
    final episodes = await _repository.shelf(series: series.id, lang: lang);
    return (
      episodes: episodes,
      search: StoryShelfSearch([
        for (final ids in series.seasons)
          for (final (i, id) in ids.indexed)
            if (episodes[id] case final entry?) (entry: entry, number: i + 1),
      ]),
    );
  }();

  @override
  Widget build(BuildContext context) {
    final language = context.select<LanguageProvider, TargetLanguage>(
      (provider) => provider.selectedLanguage,
    );
    final own = StoryLanguages.tellingFor(language);
    final lang = own ?? _chosen;
    final series = StoryCatalogue.forTelling(
      lang ?? StoryLanguages.toldIn.first,
    );

    return ContentBounds(
      child: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            sliver: SliverList.list(
              children: [
                StoryShelfHeader(
                  series: series,
                  language: lang == null ? null : StoryLanguages.byCode[lang],
                ),
                if (own == null) ...[
                  const SizedBox(height: 16),
                  StoryNotToldYet(
                    language: language,
                    chosen: _chosen,
                    onChoose: (code) => setState(() => _chosen = code),
                  ),
                ],
              ],
            ),
          ),
          if (lang != null)
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
              sliver: FutureBuilder<_Shelf>(
                future: _shelf(lang),
                builder: (context, snapshot) {
                  final shelf = snapshot.data;
                  if (shelf == null) {
                    return SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.all(32),
                        child: Center(
                          child: snapshot.hasError
                              ? const Text('Could not load the stories.')
                              : const CircularProgressIndicator(),
                        ),
                      ),
                    );
                  }
                  return SliverMainAxisGroup(
                    slivers: [
                      if (_progress case final progress?)
                        ListenableBuilder(
                          listenable: progress,
                          builder: (context, _) => _continueCard(
                            context,
                            progress,
                            series,
                            lang,
                            shelf,
                          ),
                        ),
                      SliverToBoxAdapter(
                        child: StorySearchField(
                          controller: _search,
                          onChanged: (text) =>
                              _query.value = StoryShelfSearch.fold(text),
                        ),
                      ),
                      ListenableBuilder(
                        listenable: Listenable.merge([_query, ?_progress]),
                        builder: (context, _) => StorySeasonList(
                          series: series,
                          episodes: shelf.episodes,
                          search: shelf.search,
                          query: _query.value,
                          progress: _progress?.of(lang) ?? const {},
                          onOpen: (episode) => context.router.push(
                            StoryReaderRoute(lang: lang, episode: episode),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
        ],
      ),
    );
  }

  /// "Continue watching", or "Up next" after an episode ends; nothing before
  /// the first episode has been opened.
  Widget _continueCard(
    BuildContext context,
    StoryProgressStore progress,
    StorySeries series,
    String lang,
    _Shelf shelf,
  ) {
    final resume = progress.resume(lang, series.episodes);
    final entry = resume == null ? null : shelf.episodes[resume.episode];
    if (resume == null || entry == null) {
      return const SliverToBoxAdapter(child: SizedBox.shrink());
    }
    return SliverToBoxAdapter(
      child: StoryContinueCard(
        series: series,
        entry: entry,
        resume: resume,
        onOpen: (episode, line) => context.router.push(
          StoryReaderRoute(lang: lang, episode: episode, line: line),
        ),
      ),
    );
  }
}
