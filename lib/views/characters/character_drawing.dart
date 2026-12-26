// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:auto_route/auto_route.dart';
import 'package:provider/provider.dart';
import 'package:streaming_shared_preferences/streaming_shared_preferences.dart';

// Project imports:
import 'package:words625/routing/leave_page.dart';
import 'package:words625/application/character_provider.dart';
import 'package:words625/application/language_provider.dart';
import 'package:words625/core/enums.dart';
import 'package:words625/core/responsive.dart';
import 'package:words625/core/utils.dart';
import 'package:words625/courses/alphabets/alphabets.dart';
import 'package:words625/application/game_provider.dart';
import 'package:words625/di/injection.dart';
import 'package:words625/service/speech_service.dart';
import 'package:words625/service/locator.dart';
import 'package:words625/views/characters/tracing_pad.dart';
import 'package:words625/routing/routing.gr.dart';
import 'package:words625/views/theme.dart';
import 'package:words625/views/characters/characters_app_bar.dart';
import 'package:words625/views/widgets/scene_panel.dart';
import 'package:words625/views/widgets/section_title.dart';
import 'package:words625/views/widgets/maya.dart';

enum CharacterLearningMode { vowels, consonants, random }

@RoutePage(name: 'ScriptRoute')
class CharacterPracticeScreen extends StatelessWidget {
  const CharacterPracticeScreen({super.key});

  @override
  Widget build(BuildContext context) => const Scaffold(
    appBar: CharactersAppBar(),
    body: SafeArea(child: _ScriptContent()),
  );
}

class _ScriptContent extends StatelessWidget {
  const _ScriptContent();

  @override
  Widget build(BuildContext context) {
    final language = context.watch<LanguageProvider>().selectedLanguage;
    return ContentBounds(
      maxWidth: ContentWidth.grid,
      child: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: ScenePanel(
                art: const Maya('glasses', size: 72),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Explore the script',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Tap a letter to hear it or trace it.',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 10),
                    FilledButton.icon(
                      style: compactButton,
                      onPressed: () =>
                          _practise(context, CharacterLearningMode.random),
                      icon: const Icon(Icons.shuffle_rounded, size: 18),
                      label: const Text('Mix them up'),
                    ),
                  ],
                ),
              ),
            ),
          ),
          ..._letters(
            context,
            title: 'Vowels',
            letters: getLanguageVowels(language),
            mode: CharacterLearningMode.vowels,
            color: context.appSuccess,
          ),
          ..._letters(
            context,
            title: 'Consonants',
            letters: getLanguageConsonants(language),
            mode: CharacterLearningMode.consonants,
            color: context.appViolet,
          ),
          const SliverPadding(padding: EdgeInsets.only(bottom: 24)),
        ],
      ),
    );
  }

  void _practise(BuildContext context, CharacterLearningMode mode) =>
      context.router.push(VowelAndConsonantLearningRoute(mode: mode));

  /// One group of letters: its heading, the way in to practise it, the grid.
  List<Widget> _letters(
    BuildContext context, {
    required String title,
    required Map<String, String> letters,
    required CharacterLearningMode mode,
    required Color color,
  }) => [
    SliverToBoxAdapter(
      child: SectionTitle(
        title,
        subtitle: '${letters.length} letters',
        action: FilledButton(
          style: compactButton,
          onPressed: () => _practise(context, mode),
          child: const Text('Learn'),
        ),
      ),
    ),
    SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      sliver: SliverGrid.builder(
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          // Four across on a phone, more as the window widens, instead of
          // four tiles inflated to the size of playing cards.
          maxCrossAxisExtent: 96,
          childAspectRatio: 0.82,
          crossAxisSpacing: 8,
          mainAxisSpacing: 8,
        ),
        itemCount: letters.length,
        itemBuilder: (context, index) {
          final letter = letters.entries.elementAt(index);
          return _CharacterTile(
            character: letter.key,
            pronunciation: letter.value,
            color: color,
          );
        },
      ),
    ),
  ];
}

class _CharacterTile extends StatelessWidget {
  final String character;
  final String pronunciation;
  final Color color;

  const _CharacterTile({
    required this.character,
    required this.pronunciation,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final accent = VarnamalaTheme.adaptiveAccent(context, color);
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        // Tapping the tile opens the letter. Sound stays one tap away on the
        // badge below, because the old behaviour - the whole tile silently
        // being a play button - was undiscoverable.
        onTap: () => showCharacterSheet(
          context,
          character: character,
          pronunciation: pronunciation,
          color: color,
        ),
        child: Column(
          children: [
            Expanded(
              child: Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    character,
                    style: Theme.of(
                      context,
                    ).textTheme.headlineMedium?.copyWith(color: accent),
                  ),
                ),
              ),
            ),
            SizedBox(
              height: 40,
              child: TextButton.icon(
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  foregroundColor: accent,
                ),
                onPressed: () {
                  _hear(context, character);
                  getIt<GameProvider>().bumpStat('lettersPracticed');
                },
                icon: const Icon(Icons.volume_up_rounded, size: 16),
                label: Text(
                  pronunciation,
                  semanticsLabel: 'Hear $character, $pronunciation',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
            const SizedBox(height: 3),
          ],
        ),
      ),
    );
  }
}

@RoutePage()
class VowelAndConsonantLearningPage extends StatefulWidget {
  final CharacterLearningMode mode;

  /// Letter to open on. Lets a learner start where they are curious rather
  /// than always at the top of the alphabet.
  final String? startAt;

  const VowelAndConsonantLearningPage({
    super.key,
    required this.mode,
    this.startAt,
  });

  @override
  State<VowelAndConsonantLearningPage> createState() =>
      _VowelAndConsonantLearningPageState();
}

class _VowelAndConsonantLearningPageState
    extends State<VowelAndConsonantLearningPage> {
  late Map<String, String> charactersToLearn;
  late MapEntry currentCharacter;
  late TargetLanguage targetLanguage;
  late Map<String, String> sounds;
  late Map<String, String> vowels;
  late Map<String, String> consonants;

  @override
  void initState() {
    super.initState();
    targetLanguage = context.read<LanguageProvider>().selectedLanguage;
    sounds = getLanguageSounds(targetLanguage);
    if (getIt.isRegistered<SpeechService>()) {
      getIt<SpeechService>().prepare(targetLanguage);
    }
    vowels = getLanguageVowels(targetLanguage);
    consonants = getLanguageConsonants(targetLanguage);

    // A mutable copy: this screen removes each letter as it is learned, and
    // must never do that to the shared alphabet.
    charactersToLearn = switch (widget.mode) {
      CharacterLearningMode.vowels => Map.of(vowels),
      CharacterLearningMode.consonants => Map.of(consonants),
      CharacterLearningMode.random => shuffleMap(sounds),
    };
    // Open on the requested letter by moving it to the front, so the rest of
    // the set still follows it.
    final startAt = widget.startAt;
    if (startAt != null && charactersToLearn.containsKey(startAt)) {
      final value = charactersToLearn.remove(startAt) as String;
      charactersToLearn = {startAt: value, ...charactersToLearn};
    }
    currentCharacter = charactersToLearn.entries.first;
  }

  Set<MapEntry> visitedCharacters = {};

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Close',
          icon: const Icon(Icons.close_rounded),
          onPressed: () => context.router.leave(),
        ),
        title: Text(_getModeTitle()),
      ),
      body: SafeArea(
        child: ContentBounds(
          child: Column(
            children: [
              // The canvas keeps a 3:4 shape, so it has to be bounded by the
              // height left over rather than deriving its height from the
              // window's width - which on a desktop asked for a canvas taller
              // than the screen and overflowed.
              Expanded(
                child: Center(
                  child: PreferenceBuilder<bool>(
                    preference: getIt<AppPrefs>().preferences.getBool(
                      PrefsConstants.strokeGuides,
                      defaultValue: true,
                    ),
                    builder: (_, enabled) => TracingPad(
                      key: ValueKey(currentCharacter.key),
                      letter: currentCharacter.key,
                      showGuides: enabled,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    currentCharacter.key,
                    style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                      color: context.appAccent,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Flexible(
                    child: Text(
                      currentCharacter.value,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                  ),
                  const SizedBox(width: 10),
                  IconButton.filledTonal(
                    tooltip: 'Listen',
                    onPressed: () =>
                        _hear(context, currentCharacter.key as String),
                    icon: const Icon(Icons.volume_up_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    iconAlignment: IconAlignment.end,
                    onPressed: _onLastLetter
                        ? () => context.router.leave()
                        : _next,
                    icon: Icon(
                      _onLastLetter
                          ? Icons.check_rounded
                          : Icons.arrow_forward_rounded,
                    ),
                    label: Text(_onLastLetter ? 'Done' : 'Next'),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  bool get _onLastLetter => charactersToLearn.length == 1;

  void _next() {
    context.read<CharacterProvider>().clearPoints();
    setState(() {
      visitedCharacters.add(currentCharacter);
      charactersToLearn.remove(currentCharacter.key);
      currentCharacter = charactersToLearn.entries.first;
    });
  }

  String _getModeTitle() {
    switch (widget.mode) {
      case CharacterLearningMode.vowels:
        return 'Vowels';
      case CharacterLearningMode.consonants:
        return 'Consonants';
      case CharacterLearningMode.random:
        return 'Mixed letters';
    }
  }
}

/// Opens one letter: big enough to actually see, with the two things a learner
/// wants next - hear it, and write it.
///
/// This is the answer to "the grid only lets you look". Every letter becomes a
/// way into practice, so a learner can start from the one that puzzles them
/// rather than restarting the whole alphabet.
Future<void> showCharacterSheet(
  BuildContext context, {
  required String character,
  required String pronunciation,
  required Color color,
}) {
  return showModalBottomSheet<void>(
    context: context,
    constraints: kSheetConstraints,
    showDragHandle: true,
    builder: (sheetContext) => _CharacterSheet(
      character: character,
      pronunciation: pronunciation,
      color: color,
    ),
  );
}

class _CharacterSheet extends StatelessWidget {
  const _CharacterSheet({
    required this.character,
    required this.pronunciation,
    required this.color,
  });

  final String character;
  final String pronunciation;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final accent = VarnamalaTheme.adaptiveAccent(context, color);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 130,
              height: 130,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    character,
                    style: TextStyle(
                      fontSize: 72,
                      fontWeight: FontWeight.w700,
                      color: accent,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              pronunciation,
              textAlign: TextAlign.center,
              style: Theme.of(
                context,
              ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      _hear(context, character);
                      getIt<GameProvider>().bumpStat('lettersPracticed');
                    },
                    icon: const Icon(Icons.volume_up_rounded),
                    label: const Text('Hear it'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () async {
                      final router = context.router;
                      await router.maybePop();
                      await router.push(
                        VowelAndConsonantLearningRoute(
                          mode: CharacterLearningMode.random,
                          startAt: character,
                        ),
                      );
                    },
                    icon: const Icon(Icons.draw_rounded),
                    label: const Text('Write it'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Reads [letter] itself aloud in the learner's language: its recording
/// from the language's audio site (`course_audio/<language>/alphabet.yaml`),
/// or the native device voice where there is none. Never the romanization,
/// which an English voice reads as English ("ng").
void _hear(BuildContext context, String letter) {
  final language = context.read<LanguageProvider>().selectedLanguage;
  getIt<SpeechService>().speak(letter, language: language);
}
