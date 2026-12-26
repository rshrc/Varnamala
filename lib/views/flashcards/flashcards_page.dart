// Flutter imports:
import 'package:words625/views/widgets/app_back_button.dart';
import 'package:words625/views/widgets/maya.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// Package imports:
import 'package:auto_route/auto_route.dart';

// Project imports:
import 'package:words625/core/responsive.dart';
import 'package:words625/core/enums.dart';
import 'package:words625/core/language_info.dart';
import 'package:words625/di/injection.dart';
import 'package:words625/service/flashcard_service.dart';
import 'package:words625/service/locator.dart';
import 'package:words625/service/speech_service.dart';
import 'package:words625/views/theme.dart';
import 'package:words625/views/widgets/beta_badge.dart';
import 'package:words625/views/widgets/scene_panel.dart';
import 'package:words625/views/widgets/stat_tile.dart';

@RoutePage()
class FlashcardsPage extends StatefulWidget {
  const FlashcardsPage({required this.language, super.key});

  final TargetLanguage language;

  @override
  State<FlashcardsPage> createState() => _FlashcardsPageState();
}

class _FlashcardsPageState extends State<FlashcardsPage> {
  late final FlashcardService _service = FlashcardService(getIt<AppPrefs>());
  List<Flashcard>? _cards;
  List<Flashcard> _queue = [];
  FlashcardStats? _stats;
  Object? _error;
  bool _sessionStarted = false;
  bool _revealed = false;
  bool _reverse = false;
  bool _saving = false;
  int _sessionSize = 20;
  int _index = 0;
  int _reviewed = 0;
  String _query = '';
  final Map<FlashcardRating, int> _ratings = {
    for (final rating in FlashcardRating.values) rating: 0,
  };

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _cards = null;
      _error = null;
    });
    try {
      final cards = await _service.load(widget.language);
      if (!mounted) return;
      setState(() {
        _cards = cards;
        _stats = _service.stats(cards);
        _queue = [];
        _sessionStarted = false;
        _index = 0;
      });
    } catch (error) {
      if (mounted) setState(() => _error = error);
    }
  }

  void _startSession() {
    final cards = _cards;
    if (cards == null) return;
    setState(() {
      _queue = _service.queue(cards, limit: _sessionSize);
      _sessionStarted = true;
      _index = 0;
      _reviewed = 0;
      _revealed = false;
      for (final rating in FlashcardRating.values) {
        _ratings[rating] = 0;
      }
    });
  }

  Future<void> _rate(FlashcardRating rating) async {
    if (_saving || _index >= _queue.length) return;
    setState(() => _saving = true);
    try {
      await _service.rate(_queue[_index], rating);
      if (!mounted) return;
      setState(() {
        _ratings[rating] = (_ratings[rating] ?? 0) + 1;
        _reviewed++;
        _index++;
        _revealed = false;
        _stats = _service.stats(_cards!);
      });
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _resetSchedule() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: Icon(Icons.restart_alt_rounded, color: context.appDanger),
        title: const Text('Reset flashcard schedule?'),
        content: const Text(
          'Every card in this language will become new again. Course and '
          'lesson progress will not be changed.',
        ),
        actions: [
          TextButton(
            onPressed: () => dialogContext.router.pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => dialogContext.router.pop(true),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await _service.reset(widget.language);
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    final info = languageInfo(widget.language);
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          leading: const AppBackButton(),
          title: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Flashcards'),
              SizedBox(width: 7),
              BetaBadge(compact: true),
            ],
          ),
          actions: [
            IconButton(
              tooltip: 'Reset flashcard schedule',
              onPressed: _cards == null ? null : _resetSchedule,
              icon: Icon(Icons.restart_alt_rounded, color: context.appWarning),
            ),
          ],
          bottom: const PreferredSize(
            preferredSize: Size.fromHeight(kTextTabBarHeight + 20),
            // Two tabs spread across a desktop window sit nowhere near the
            // content they switch, so they keep to the same column.
            child: ContentBounds(
              maxWidth: ContentWidth.column,
              child: TabBar(
                tabs: [
                  Tab(icon: Icon(Icons.style_rounded), text: 'Review'),
                  Tab(icon: Icon(Icons.search_rounded), text: 'Browse'),
                ],
              ),
            ),
          ),
        ),
        body: _body(info),
      ),
    );
  }

  Widget _body(LanguageInfo info) {
    if (_error != null) {
      return ContentBounds(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.cloud_off_rounded,
                  size: 48,
                  color: context.appDanger,
                ),
                const SizedBox(height: 12),
                const Text('Could not load this vocabulary deck.'),
                const SizedBox(height: 12),
                OutlinedButton(
                  onPressed: _load,
                  child: const Text('Try again'),
                ),
              ],
            ),
          ),
        ),
      );
    }
    final cards = _cards;
    if (cards == null) {
      return Center(child: CircularProgressIndicator(color: context.appAccent));
    }
    // Reviewing is a single-column activity: one card, one decision. Browsing
    // is a list, so it gets the wider measure. Both are bounded here so every
    // state of both tabs - overview, session, summary, caught-up - inherits it.
    return TabBarView(
      children: [
        ContentBounds(
          maxWidth: ContentWidth.column,
          child: _reviewTab(info, cards),
        ),
        ContentBounds(
          maxWidth: ContentWidth.feed,
          child: _browseTab(info, cards),
        ),
      ],
    );
  }

  Widget _reviewTab(LanguageInfo info, List<Flashcard> cards) {
    if (!_sessionStarted) return _deckOverview(info);
    if (_queue.isEmpty) return _caughtUp();
    if (_index >= _queue.length) return _sessionSummary();

    final card = _queue[_index];
    final front = _reverse ? card.meaning : card.term;
    final back = _reverse ? card.term : card.meaning;
    final progress = (_index + (_revealed ? 0.5 : 0)) / _queue.length;

    // The card takes whatever height the window leaves, so a phone is filled
    // and the buttons sit at the bottom under the thumb. Both button states
    // share one slot of fixed height: the rating row lands exactly where
    // "Show answer" was, and nothing above it moves when the answer appears.
    const actionsHeight = 104.0;
    const chrome = 16 + 22 + 18 + 18 + actionsHeight + 20;
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.space): _reveal,
        const SingleActivator(LogicalKeyboardKey.enter): _reveal,
        const SingleActivator(LogicalKeyboardKey.digit1): () =>
            _rateIfRevealed(FlashcardRating.again),
        const SingleActivator(LogicalKeyboardKey.digit2): () =>
            _rateIfRevealed(FlashcardRating.hard),
        const SingleActivator(LogicalKeyboardKey.digit3): () =>
            _rateIfRevealed(FlashcardRating.good),
        const SingleActivator(LogicalKeyboardKey.digit4): () =>
            _rateIfRevealed(FlashcardRating.easy),
      },
      child: Focus(
        autofocus: true,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final slot = (constraints.maxHeight - chrome).clamp(
              300.0,
              double.infinity,
            );
            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
              child: Column(
                children: [
                  SizedBox(
                    height: 22,
                    child: Row(
                      children: [
                        Expanded(
                          child: LinearProgressIndicator(
                            value: progress,
                            minHeight: 10,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          '${_index + 1}/${_queue.length}',
                          style: Theme.of(context).textTheme.labelLarge,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    height: slot,
                    child: Center(
                      child: SizedBox(
                        // A desktop window is tall; a card twice the
                        // height of a phone's reads as empty, not grand.
                        height: slot.clamp(300.0, 600.0),
                        width: double.infinity,
                        child: _flashcard(info, card, front, back),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    height: actionsHeight,
                    child: Align(
                      alignment: Alignment.bottomCenter,
                      child: _revealed ? _ratingButtons() : _showAnswerButton(),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  void _reveal() {
    if (!_revealed) setState(() => _revealed = true);
  }

  void _rateIfRevealed(FlashcardRating rating) {
    if (_revealed) _rate(rating);
  }

  Widget _showAnswerButton() {
    return SizedBox(
      width: double.infinity,
      height: 64,
      child: FilledButton.icon(
        onPressed: _reveal,
        icon: const Icon(Icons.visibility_rounded),
        label: const Text('Show answer'),
      ),
    );
  }

  Widget _flashcard(
    LanguageInfo info,
    Flashcard card,
    String front,
    String back,
  ) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final ink = _revealed ? scheme.onPrimaryContainer : context.appTextPrimary;
    return Semantics(
      button: !_revealed,
      label: _revealed ? 'Flashcard answer: $back' : 'Flashcard: $front',
      child: GestureDetector(
        onTap: _revealed ? null : _reveal,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          padding: const EdgeInsets.fromLTRB(24, 22, 24, 24),
          decoration: ShapeDecoration(
            color: _revealed ? scheme.primaryContainer : context.appSurface,
            shape: context.appCardShape(
              accent: _revealed ? context.appAccent : null,
              depth: 6,
            ),
          ),
          child: Column(
            children: [
              Text(
                _reverse ? 'ENGLISH' : info.englishName.toUpperCase(),
                style: text.labelMedium?.copyWith(
                  color: _revealed
                      ? scheme.onPrimaryContainer
                      : context.appTextSecondary,
                  letterSpacing: 1.2,
                  fontWeight: FontWeight.w800,
                ),
              ),
              // The prompt keeps the upper half to itself, so revealing the
              // answer below it never pushes it around.
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          front,
                          textAlign: TextAlign.center,
                          style: text.headlineLarge?.copyWith(
                            color: ink,
                            fontWeight: FontWeight.w800,
                            height: 1.2,
                          ),
                        ),
                        const SizedBox(height: 14),
                        IconButton.filledTonal(
                          tooltip: 'Hear ${card.term}',
                          onPressed: () => getIt<SpeechService>().speak(
                            card.term,
                            language: widget.language,
                          ),
                          icon: const Icon(Icons.volume_up_rounded),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Divider(
                color: _revealed
                    ? scheme.onPrimaryContainer.withValues(alpha: 0.18)
                    : Colors.transparent,
              ),
              Expanded(
                child: Center(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 220),
                    child: _revealed
                        ? SingleChildScrollView(
                            key: const ValueKey('answer'),
                            child: Text(
                              back,
                              textAlign: TextAlign.center,
                              style: text.headlineSmall?.copyWith(
                                color: scheme.onPrimaryContainer,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          )
                        : Row(
                            key: const ValueKey('hint'),
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.touch_app_rounded,
                                size: 18,
                                color: context.appTextSecondary,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'Tap to reveal',
                                style: text.bodyMedium?.copyWith(
                                  color: context.appTextSecondary,
                                ),
                              ),
                            ],
                          ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _deckOverview(LanguageInfo info) {
    final stats = _stats!;
    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
      children: [
        ScenePanel(
          art: const Maya('weights', size: 80),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${info.englishName} · ${info.nativeName}',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 4),
              Text(
                'Hard words come back sooner. Easy ones rest longer.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        _statsGrid(stats),
        const SizedBox(height: 22),
        Text('Card direction', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 10),
        SegmentedButton<bool>(
          segments: [
            ButtonSegment(
              value: false,
              icon: const Icon(Icons.arrow_forward_rounded),
              label: Text(info.englishName),
            ),
            const ButtonSegment(
              value: true,
              icon: Icon(Icons.arrow_back_rounded),
              label: Text('English'),
            ),
          ],
          selected: {_reverse},
          onSelectionChanged: (selection) =>
              setState(() => _reverse = selection.first),
        ),
        const SizedBox(height: 20),
        Text('Session size', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          children: [10, 20, 50]
              .map(
                (size) => ChoiceChip(
                  label: Text('$size cards'),
                  selected: _sessionSize == size,
                  onSelected: (_) => setState(() => _sessionSize = size),
                ),
              )
              .toList(),
        ),
        const SizedBox(height: 24),
        FilledButton.icon(
          onPressed: _startSession,
          icon: const Icon(Icons.play_arrow_rounded),
          label: Text(
            stats.due > 0 ? 'Review ${stats.due} due cards' : 'Learn new cards',
          ),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.phone_android_rounded, size: 16, color: context.appInfo),
            const SizedBox(width: 6),
            Text(
              'Review schedules stay on this device.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ],
    );
  }

  Widget _statsGrid(FlashcardStats stats) {
    final tiles = [
      StatTile(
        icon: const Icon(Icons.auto_awesome_rounded),
        accent: context.appInfo,
        value: '${stats.newCards}',
        label: 'New',
      ),
      StatTile(
        icon: const Icon(Icons.schedule_rounded),
        accent: context.appDanger,
        value: '${stats.due}',
        label: 'Due',
      ),
      StatTile(
        icon: const Icon(Icons.trending_up_rounded),
        accent: context.appWarning,
        value: '${stats.learning}',
        label: 'Learning',
      ),
      StatTile(
        icon: const Icon(Icons.verified_rounded),
        accent: context.appSuccess,
        value: '${stats.mastered}',
        label: 'Mastered',
      ),
    ];
    return Column(
      spacing: 10,
      children: [StatRow(tiles.sublist(0, 2)), StatRow(tiles.sublist(2))],
    );
  }

  Widget _ratingButtons() {
    return Column(
      children: [
        Text(
          'How well did you remember?',
          style: Theme.of(context).textTheme.titleSmall,
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            _RatingButton(
              label: 'Again',
              interval: '10m',
              color: context.appDanger,
              onTap: () => _rate(FlashcardRating.again),
              enabled: !_saving,
            ),
            const SizedBox(width: 8),
            _RatingButton(
              label: 'Hard',
              interval: '1d',
              color: context.appWarning,
              onTap: () => _rate(FlashcardRating.hard),
              enabled: !_saving,
            ),
            const SizedBox(width: 8),
            _RatingButton(
              label: 'Good',
              interval: '1–3d',
              color: context.appInfo,
              onTap: () => _rate(FlashcardRating.good),
              enabled: !_saving,
            ),
            const SizedBox(width: 8),
            _RatingButton(
              label: 'Easy',
              interval: '4d+',
              color: context.appSuccess,
              onTap: () => _rate(FlashcardRating.easy),
              enabled: !_saving,
            ),
          ],
        ),
      ],
    );
  }

  Widget _caughtUp() {
    return _CenteredMessage(
      icon: Icons.task_alt_rounded,
      color: context.appSuccess,
      title: 'You are caught up',
      message: 'No cards are due and there are no new cards in this deck.',
      actionLabel: 'Back to deck',
      onAction: () => setState(() => _sessionStarted = false),
    );
  }

  Widget _sessionSummary() {
    return _CenteredMessage(
      icon: Icons.celebration_rounded,
      color: context.appWarning,
      title: 'Session complete',
      message:
          '$_reviewed cards reviewed · '
          '${_ratings[FlashcardRating.again]} again · '
          '${_ratings[FlashcardRating.good]} good · '
          '${_ratings[FlashcardRating.easy]} easy',
      actionLabel: 'Review more',
      onAction: _startSession,
    );
  }

  Widget _browseTab(LanguageInfo info, List<Flashcard> cards) {
    final needle = _query.trim().toLowerCase();
    final filtered = needle.isEmpty
        ? cards
        : cards
              .where(
                (card) =>
                    card.term.toLowerCase().contains(needle) ||
                    card.meaning.toLowerCase().contains(needle),
              )
              .toList();
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: TextField(
            onChanged: (value) => setState(() => _query = value),
            decoration: InputDecoration(
              hintText: 'Search ${info.englishName} or English',
              prefixIcon: const Icon(Icons.search_rounded),
              suffixText: '${filtered.length}/${cards.length}',
            ),
          ),
        ),
        Expanded(
          child: filtered.isEmpty
              ? Center(
                  child: Text(
                    'No matching cards',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                )
              : ListView.separated(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
                  itemCount: filtered.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final card = filtered[index];
                    return Card(
                      margin: EdgeInsets.zero,
                      child: ListTile(
                        title: Text(
                          card.term,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: Text(card.meaning),
                        trailing: IconButton(
                          tooltip: 'Hear ${card.term}',
                          onPressed: () => getIt<SpeechService>().speak(
                            card.term,
                            language: widget.language,
                          ),
                          icon: Icon(
                            Icons.volume_up_rounded,
                            color: context.appInfo,
                          ),
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class _RatingButton extends StatelessWidget {
  const _RatingButton({
    required this.label,
    required this.interval,
    required this.color,
    required this.onTap,
    required this.enabled,
  });

  final String label;
  final String interval;
  final Color color;
  final VoidCallback onTap;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: OutlinedButton(
        onPressed: enabled ? onTap : null,
        style: ButtonStyle(
          foregroundColor: WidgetStatePropertyAll(color),
          minimumSize: const WidgetStatePropertyAll(Size.fromHeight(64)),
          padding: const WidgetStatePropertyAll(
            EdgeInsets.symmetric(horizontal: 2, vertical: 8),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 2),
            Text(
              interval,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}

class _CenteredMessage extends StatelessWidget {
  const _CenteredMessage({
    required this.icon,
    required this.color,
    required this.title,
    required this.message,
    required this.actionLabel,
    required this.onAction,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String message;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 62, color: color),
            const SizedBox(height: 18),
            Text(
              title,
              style: Theme.of(
                context,
              ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 22),
            FilledButton(onPressed: onAction, child: Text(actionLabel)),
          ],
        ),
      ),
    );
  }
}
