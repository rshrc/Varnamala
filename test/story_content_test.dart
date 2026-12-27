import 'package:flutter_test/flutter_test.dart';
import 'package:words625/core/enums.dart';
import 'package:words625/courses/story.dart';
import 'package:words625/domain/story.dart';
import 'package:words625/views/story/reader/widgets/story_word_gloss.dart';
import 'package:words625/views/story/scene/bubbles/bubble_icons.dart';
import 'package:words625/views/story/scene/engine/moves.dart';
import 'package:words625/views/story/scene/staging/story_backdrops.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<StoryEpisode> load(String lang, [String episode = 's1e01']) =>
      StoryRepository().load(
        series: StoryCatalogue.forTelling(lang).id,
        episode: episode,
        lang: lang,
      );

  /// Every telling of every episode, across every series.
  final tellings = [
    for (final series in StoryCatalogue.all)
      for (final episode in series.episodes)
        for (final lang in series.tellings) (episode, lang),
  ];

  /// Every episode once, in the first language its series is told in: for
  /// checks on the scene, which all of an episode's tellings share.
  final scenes = [
    for (final series in StoryCatalogue.all)
      for (final episode in series.episodes) (episode, series.tellings.first),
  ];

  /// Panels the reader actually shows: those set somewhere already drawn.
  List<String> drawn(StoryEpisode story) => [
    for (final panel in story.scene.panels)
      if (storyDrawnBackdrops.contains(panel.background)) panel.id,
  ];

  group('Story sample episode', () {
    for (final (episode, lang) in tellings) {
      test('$episode: the $lang telling fits the scene', () async {
        final story = await load(lang, episode);
        expect(story.telling.problemsAgainst(story.scene), isEmpty);
        expect(story.language, isNotNull);
        expect(story.telling.isBeta, isTrue);
      });
    }

    test(
      'one scene, two tellings: the same cue hangs off different words',
      () async {
        final kannada = await load('kn');
        final hindi = await load('hi');
        String shrugWord(StoryEpisode story) => story
            .telling
            .lines['b09']!
            .tokens
            .firstWhere((token) => token.cue == 'raju.shrug')
            .roman;
        expect(shrugWord(kannada), 'maaDtilla');
        expect(shrugWord(hindi), 'kharaab');
      },
    );

    test(
      'every move a drawn scene asks of a person exists in the move library',
      () async {
        for (final (episode, lang) in tellings) {
          final story = await load(lang, episode);
          final scene = story.scene;
          for (final panelId in drawn(story)) {
            final panel = scene.panel(panelId);
            final people = {
              for (final c in panel.characters)
                if (c.rig != 'char.cow') c.id,
            };
            final cuesUsed = <String>{
              for (final beat in scene.beatsIn(panelId)) ...[
                ...beat.onStart,
                ...beat.onEnd,
                for (final token in story.telling.lines[beat.id]!.tokens)
                  if (token.cue != null) token.cue!,
              ],
            };
            for (final id in cuesUsed) {
              final cue = scene.cues[id]!;
              final onStage =
                  people.contains(cue.target) ||
                  panel.props.any((p) => p.id == cue.target) ||
                  panel.characters.any((c) => c.id == cue.target) ||
                  (storyBackdropActors[panel.background]?.contains(
                        cue.target,
                      ) ??
                      false);
              expect(
                onStage,
                isTrue,
                reason: '$lang $panelId: $id targets nobody in the scene',
              );
              if (people.contains(cue.target)) {
                expect(storyMoveNames, contains(cue.anim), reason: '$lang $id');
              }
            }
          }
        }
      },
    );

    test(
      'Dev is shocked by the first price, not by his own counter-offer',
      () async {
        final story = await load('kn');
        final beats = story.scene.beatsIn('p2');
        final firstPrice = beats.indexWhere(
          (beat) => story.telling.lines[beat.id]!.tokens.any(
            (token) => token.cue == 'raju.fingers',
          ),
        );
        final shock = beats.indexWhere(
          (beat) => beat.onStart.contains('dev.shock'),
        );
        expect(shock, firstPrice + 1);
        expect(beats[shock].delivery, 'shocked');
      },
    );

    test(
      'the meter shows broken when Raju says so, not when Dev mentions it',
      () async {
        final story = await load('kn');
        final cues = {
          for (final beat in story.scene.beatsIn('p2'))
            for (final token in story.telling.lines[beat.id]!.tokens)
              if (token.cue != null) token.cue!: beat.speaker,
        };
        expect(cues['meter.tap'], 'dev');
        expect(cues['meter.broken'], 'raju');
      },
    );

    test(
      'everyone who speaks is cast, and the two men are pitched apart',
      () async {
        final scene = (await load('kn')).scene;
        for (final beat in scene.beats) {
          if (beat.isNarration) continue;
          expect(scene.cast, contains(beat.speaker), reason: beat.id);
        }
        expect(scene.cast['dev']!.gender, 'male');
        expect(scene.cast['raju']!.pitch, lessThan(scene.cast['dev']!.pitch));
      },
    );

    test('every spoken beat in a drawn scene has a picture bubble', () async {
      for (final (episode, lang) in scenes) {
        final story = await load(lang, episode);
        for (final beat in [
          for (final id in drawn(story)) ...story.scene.beatsIn(id),
        ].where((beat) => !beat.isNarration)) {
          expect(
            beat.bubble,
            isNotNull,
            reason: '$episode ${beat.id} fails the mute test',
          );
          expect(
            beat.bubble!.icons.where(
              (icon) => !storyBubbleIcons.contains(icon),
            ),
            isEmpty,
            reason: '$lang $episode ${beat.id} names an undrawn icon',
          );
        }
      }
    });

    test('all new Tamil and Malayalam panels have drawn sets', () async {
      final additions = [
        for (final episode in StoryCatalogue.riyaInChennai.seasons[1])
          (episode, 'ta'),
        for (final episode in StoryCatalogue.meeraInKochi.episodes)
          (episode, 'ml'),
      ];
      for (final (episode, lang) in additions) {
        final story = await load(lang, episode);
        expect(
          drawn(story),
          hasLength(story.scene.panels.length),
          reason: '$lang $episode has an undrawn set',
        );
      }
    });

    test('each episode ends on a cliffhanger', () async {
      for (final (episode, lang) in scenes) {
        final beats = (await load(lang, episode)).scene.beats;
        expect(beats.last.cliffhanger, isTrue, reason: episode);
      }
    });
  });

  group('the meaning shown on a long press', () {
    test('gives the gloss, the parts and where the word comes from', () async {
      final token = (await load('kn')).telling.lines['b11']!.tokens[2];
      final text = storyGloss(token, StorySpelling.casual).toPlainText();
      expect(text, contains('uurige'));
      expect(text, contains('to (this) town'));
      expect(text, contains('uur · ige (to)'));
      expect(text, contains('from: uuru'));
    });

    test('says when a word is borrowed from English', () async {
      final token = (await load('kn')).telling.lines['b09']!.tokens[0];
      expect(
        storyGloss(token, StorySpelling.casual).toPlainText(),
        contains('borrowed from English'),
      );
    });
  });

  group('roman text', () {
    test('punctuation is recovered from the native sentence', () async {
      final line = (await load('kn')).telling.lines['b04']!;
      expect(line.trailingPunctuation(), ['!', '', '?']);
      final comma = (await load('kn')).telling.lines['b09']!;
      expect(comma.trailingPunctuation(), ['', '', ',', '.']);
    });

    test('a danda reads as a full stop', () async {
      final line = (await load('hi')).telling.lines['b01']!;
      expect(line.trailingPunctuation().last, '.');
    });

    test(
      'a line splits into sentences, so the reader can pause between them',
      () async {
        final line = (await load('kn')).telling.lines['b05']!;
        final sentences = line.sentences();
        expect(sentences, hasLength(2));
        expect((sentences[0].first, sentences[0].last), (0, 0));
        expect((sentences[1].first, sentences[1].last), (1, 1));
        expect(sentences[0].native, 'ಬರ್ತೀನಿ.');
        // A comma is a breath inside a sentence, not the end of one.
        expect(
          (await load('kn')).telling.lines['b09']!.sentences(),
          hasLength(1),
        );
      },
    );

    test('the cast is named by the telling', () async {
      for (final lang in ['kn', 'hi']) {
        final strings = (await load(lang)).telling.strings;
        expect(strings['name.raju']!.roman, 'Raju Autowala');
      }
    });

    test('casual spelling drops capitals and spells out nasals', () {
      expect(StorySpelling.casual.show('miiTar'), 'miitar');
      expect(StorySpelling.casual.show('chale~ge'), 'chalenge');
      expect(StorySpelling.precise.show('miiTar'), 'miiTar');
    });
  });

  group('recorded voices', () {
    test('Odia and Telugu shelves lead to recorded episodes', () async {
      for (final (language, code, seriesId, count) in [
        (TargetLanguage.odia, 'or', 'sourav-in-bhubaneswar', 10),
        (TargetLanguage.telugu, 'te', 'simran-in-hyderabad', 6),
      ]) {
        expect(StoryLanguages.tellingFor(language), code);
        final series = StoryCatalogue.forTelling(code);
        expect(series.id, seriesId);
        expect(series.episodes.length, greaterThanOrEqualTo(count));
        final shelf = await StoryRepository().shelf(series: seriesId, lang: code);
        for (final id in series.episodes) {
          expect(shelf.containsKey(id), isTrue, reason: '$code/$id');
          final story = await load(code, id);
          for (final line in story.telling.lines.values) {
            expect(story.audioFor(line), isNotNull, reason: '$code/$id');
          }
        }
      }
    });

    final pairs = tellings;

    test(
      'a line is directed once, or once per sentence in every telling',
      () async {
        for (final (episode, lang) in pairs) {
          final story = await load(lang, episode);
          for (final beat in story.scene.beats) {
            final sentences = story.telling.lines[beat.id]!.sentences().length;
            expect(
              beat.tags.length <= 1 || beat.tags.length == sentences,
              isTrue,
              reason:
                  '$episode/$lang ${beat.id}: '
                  '${beat.tags.length} tags for $sentences sentences',
            );
          }
        }
      },
    );

    test(
      'every recorded line is named for its beat and timed in order',
      () async {
        for (final (episode, lang) in pairs) {
          final story = await load(lang, episode);
          for (final entry in story.telling.lines.entries) {
            final file = story.recordingFile(entry.value);
            if (file == null) continue;
            final where = '$episode/$lang ${entry.key}';
            final clip = entry.value.clip;
            if (clip == null) {
              expect(file, '$episode-${entry.key}.mp3', reason: where);
            } else {
              // A line inside its scene's take (tool/render_story_takes.rb).
              final panel = story.scene.beats
                  .firstWhere((b) => b.id == entry.key)
                  .panel;
              expect(
                file,
                matches(RegExp('^takes/$episode-$panel(\\.\\d+)?\\.mp3\$')),
                reason: where,
              );
              expect(clip, hasLength(2), reason: where);
              expect(clip.first < clip.last, isTrue, reason: where);
              expect(
                entry.value.tokens.last.time!.end <= clip.last - clip.first,
                isTrue,
                reason: '$where: words run past the end of the line',
              );
            }
            expect(
              story.audioFor(entry.value),
              '${StoryAudio.baseFor(lang)}$file',
              reason: where,
            );
            var last = 0;
            for (final token in entry.value.tokens) {
              final time = token.time;
              expect(time, isNotNull, reason: '$where ${token.roman}: untimed');
              expect(time!.start <= time.end, isTrue, reason: where);
              expect(
                time.start >= last,
                isTrue,
                reason: '$where ${token.roman}',
              );
              last = time.start;
            }
            // A line whose words all read 0 ms never moves its highlight.
            expect(
              entry.value.tokens.last.time!.end,
              greaterThan(0),
              reason: '$where: timings are all zero',
            );
          }
        }
      },
    );

    test('every chained cue names a cue the scene has', () async {
      for (final (episode, lang) in scenes) {
        final scene = (await load(lang, episode)).scene;
        for (final cue in scene.cues.values) {
          for (final step in cue.then) {
            expect(
              scene.cues,
              contains(step.cue),
              reason: '$episode: ${step.cue}',
            );
          }
        }
      }
    });

    test('every line has its English, in every telling', () async {
      for (final (episode, lang) in pairs) {
        final story = await load(lang, episode);
        for (final entry in story.telling.lines.entries) {
          expect(
            entry.value.translation?.trim(),
            isNotEmpty,
            reason: '$episode/$lang ${entry.key} has no translation',
          );
        }
      }
    });

    test('the app and the recorder agree on how a word is keyed', () {
      expect(StoryAudio.wordKey('ಮಾಡ್ತಿಲ್ಲ,'), 'ಮಾಡ್ತಿಲ್ಲ');
      expect(StoryAudio.wordKey('ನೂರೈವತ್ತಾ?!'), 'ನೂರೈವತ್ತಾ');
      expect(StoryAudio.wordKey('है।'), 'है');
    });
  });
}
