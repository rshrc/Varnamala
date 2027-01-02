import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:streaming_shared_preferences/streaming_shared_preferences.dart';
import 'package:words625/application/lesson/interactive_course_progress.dart';
import 'package:words625/application/match/match_deck.dart';
import 'package:words625/application/match/match_memory.dart';
import 'package:words625/core/enums.dart';
import 'package:words625/courses/concept_catalogue.dart';
import 'package:words625/courses/course_repository.dart';
import 'package:words625/courses/match/learned_words.dart';
import 'package:words625/courses/match/match_meaning.dart';
import 'package:words625/courses/word_dictionary.dart';
import 'package:words625/di/injection.dart';
import 'package:words625/domain/course/course.dart';
import 'package:words625/domain/match/learned_word.dart';
import 'package:words625/service/locator.dart';
import 'package:words625/service/word_scripts.dart';

/// Match Madness asks only about words the learner has met, never puts
/// English in both columns, and brings back what they get wrong.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('a loanword beside its English', () {
    for (final (word, gloss) in const [
      ('paas', 'pass'),
      ('saar', 'sir'),
      ('mobile', 'mobile phone'),
      ('auto', 'auto-rickshaw'),
      ('tikat', 'ticket'),
      ('bill-a', 'the bill'),
    ]) {
      test('$word is "$gloss" again', () {
        expect(looksLikeItsGloss(word, gloss), isTrue);
      });
    }

    for (final (word, gloss) in const [
      ('onnu', 'one'),
      ('kaapi', 'coffee'),
      ('neeru', 'water'),
      ('mane', 'house'),
      ('bele', 'price'),
    ]) {
      test('$word is not "$gloss" respelled', () {
        expect(looksLikeItsGloss(word, gloss), isFalse);
      });
    }
  });

  group('a gloss on a tile', () {
    for (final (gloss, meaning) in const [
      ('water', 'water'),
      ('then, at that time', 'then'),
      ('lentils/dal', 'lentils'),
      ('dosa (food)', 'dosa'),
      ('to (dative suffix)', null),
      ('does (he) go?', null),
      ('(question marker)', null),
      ('the thing that everyone keeps asking about', null),
    ]) {
      test('"$gloss" reads "$meaning"', () {
        expect(matchMeaning(gloss), meaning);
      });
    }
  });

  group('words from the path', () {
    late List<Course> courses;
    late Map<String, String> dictionary;
    late Map<String, Concept> concepts;
    late Map<String, dynamic> scripts;

    setUpAll(() async {
      final repository = CourseRepository();
      courses = [
        for (final group in await repository.courses(
          TargetLanguage.kannada,
          firstName: '',
        ))
          ...group,
      ];
      dictionary = await repository.dictionary(TargetLanguage.kannada);
      concepts = await ConceptCatalogue().load();
      scripts = await loadWordScripts(rootBundle, TargetLanguage.kannada)!;
    });

    List<InteractiveCourseProgressSnapshot> progress(int finished) => [
      for (var i = 0; i < courses.length; i++)
        InteractiveCourseProgressSnapshot(
          completedUnits: i < finished ? courses[i].levels!.length : 0,
          stageIndex: 0,
          totalUnits: courses[i].levels!.length,
        ),
    ];

    List<LearnedWord> words(int finished) => LearnedWords.fromPath(
      courses: courses,
      progress: progress(finished),
      dictionary: dictionary,
      concepts: concepts,
      scripts: scripts,
    );

    test('a new learner gets the first First words level, with pictures', () {
      final first = words(0);
      final firstLevel = {
        for (final word in courses.first.levels!.first.words!) word.word,
      };
      expect(first.length, greaterThanOrEqualTo(MatchDeck.maxNewOnBoard * 3));
      expect(first.map((word) => word.word), everyElement(isIn(firstLevel)));
      expect(first.map((word) => word.art), everyElement(isNotNull));
      expect(first.map((word) => word.script), everyElement(isNotNull));
    });

    test('nothing comes from past the course the learner is on', () {
      final reached = words(3);
      final lastStep = [
        for (final course in courses.take(4)) course.levels!.length,
      ].reduce((a, b) => a + b);
      // Three courses finished, and the first level of the fourth.
      final currentLevel = lastStep - courses[3].levels!.length + 1;
      expect(
        reached.map((word) => word.step),
        everyElement(lessThan(currentLevel)),
      );
      expect(reached.where((word) => word.isPreview), isEmpty);
    });

    test('no pair puts English in both columns', () {
      final reached = words(courses.length);
      expect(reached.length, greaterThan(300));
      for (final word in reached) {
        expect(
          looksLikeItsGloss(word.word, word.meaning),
          isFalse,
          reason: '${word.word} = ${word.meaning}',
        );
      }
      final spelled = {for (final word in reached) word.word};
      for (final loan in ['paas', 'saar', 'mobile', 'auto', 'a', 'ge']) {
        expect(spelled, isNot(contains(loan)));
      }
    });
  });

  group('the deck', () {
    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      getIt.registerSingleton<AppPrefs>(
        AppPrefs(await StreamingSharedPreferences.instance),
      );
    });

    tearDown(() => getIt.reset());

    final known = [
      for (var i = 0; i < 20; i++)
        LearnedWord(word: 'word$i', meaning: 'meaning $i', step: i),
    ];

    MatchDeck deck({List<LearnedWord>? words, MatchMemory? memory}) =>
        MatchDeck(
          words: words ?? known,
          memory: memory ?? MatchMemory.empty(TargetLanguage.kannada),
          random: Random(7),
        );

    test('never deals two words of one meaning together', () {
      final words = [
        ...known.take(8),
        const LearnedWord(word: 'aadare', meaning: 'but', step: 20),
        const LearnedWord(word: 'aadaru', meaning: 'But', step: 21),
      ];
      final cards = deck(words: words);
      final board = <LearnedWord>[];
      for (var i = 0; i < words.length; i++) {
        final next = cards.draw(board);
        if (next == null) break;
        board.add(next);
      }
      expect(
        board.where((word) => word.meaning.toLowerCase() == 'but'),
        hasLength(1),
      );
    });

    test('brings at most two new words onto a board of known ones', () {
      final memory = MatchMemory.empty(TargetLanguage.kannada);
      final seen = MatchDeck(words: known.take(10).toList(), memory: memory);
      for (final word in known.take(10)) {
        seen.matched(word);
      }
      final cards = deck(memory: memory);
      final board = <LearnedWord>[];
      for (var i = 0; i < 6; i++) {
        board.add(cards.draw(board)!);
      }
      expect(board.where(cards.isNew).length, lessThanOrEqualTo(2));
    });

    test('a missed word comes back soon after it is matched', () {
      final cards = deck();
      final board = <LearnedWord>[];
      for (var i = 0; i < 6; i++) {
        board.add(cards.draw(board)!);
      }
      final missed = board.first;
      cards
        ..missed(missed)
        ..matched(missed);
      board.remove(missed);

      final next = <LearnedWord>[];
      for (var i = 0; i <= MatchDeck.comeBackAfter; i++) {
        final drawn = cards.draw(board)!;
        next.add(drawn);
        board
          ..removeAt(0)
          ..add(drawn);
      }
      expect(next, contains(missed));
      expect(cards.toPractise, [missed]);
    });

    test('a clean match counts once a run, a miss costs a box', () {
      final memory = MatchMemory.empty(TargetLanguage.kannada);
      final word = known.first;
      final cards = deck(memory: memory)
        ..matched(word)
        ..matched(word);
      expect(memory.of(word.word).box, 1);
      expect(cards.strongerCount, 1);

      final next = MatchDeck(words: known, memory: memory..runs = 1)
        ..missed(word)
        ..matched(word);
      expect(memory.of(word.word).box, 0);
      expect(memory.of(word.word).misses, 1);
      expect(next.strongerCount, 0);
    });

    test('every known word comes round, not the same few', () {
      final memory = MatchMemory.empty(TargetLanguage.kannada);
      final first = MatchDeck(words: known, memory: memory);
      for (final word in known) {
        first.matched(word);
      }
      final cards = deck(memory: memory..runs = 1);
      final board = <LearnedWord>[];
      final drawn = <String>{};
      for (var i = 0; i < 60; i++) {
        final next = cards.draw(board)!;
        drawn.add(next.word);
        board.add(next);
        if (board.length > 6) cards.matched(board.removeAt(0));
      }
      expect(drawn, hasLength(known.length));
    });

    test('missing a word and matching it again does not climb a box', () {
      final memory = MatchMemory.empty(TargetLanguage.kannada);
      final word = known.first;
      final cards = deck(memory: memory);
      for (var i = 0; i < 5; i++) {
        cards
          ..matched(word)
          ..missed(word)
          ..matched(word);
      }
      expect(memory.of(word.word).box, 0);
      expect(cards.newlyMasteredCount, 0);
    });

    test('what a run learned is still there next time', () async {
      final memory = MatchMemory.load(TargetLanguage.kannada);
      final cards = deck(memory: memory)..matched(known.first);
      memory.bestScore = 120;
      await cards.finish();

      final again = MatchMemory.load(TargetLanguage.kannada);
      expect(again.runs, 1);
      expect(again.bestScore, 120);
      expect(again.of(known.first.word).box, 1);
      expect(MatchMemory.load(TargetLanguage.tamil).runs, 0);
    });
  });
  group('words in their own script', () {
    // Each language with a script list, and the Unicode block it is written in.
    const blocks = {
      TargetLanguage.hindi: (0x0900, 0x097F),
      TargetLanguage.nepali: (0x0900, 0x097F),
      TargetLanguage.urdu: (0x0600, 0x06FF),
      TargetLanguage.assamese: (0x0980, 0x09FF),
      TargetLanguage.kannada: (0x0C80, 0x0CFF),
      TargetLanguage.tamil: (0x0B80, 0x0BFF),
      TargetLanguage.telugu: (0x0C00, 0x0C7F),
      TargetLanguage.malayalam: (0x0D00, 0x0D7F),
      TargetLanguage.odia: (0x0B00, 0x0B7F),
    };

    for (final MapEntry(key: language, value: (first, last))
        in blocks.entries) {
      test(
        '${language.name} words show the script, and only the script',
        () async {
          final repository = CourseRepository();
          final courses = [
            for (final group in await repository.courses(
              language,
              firstName: '',
            ))
              ...group,
          ];
          final words = LearnedWords.fromPath(
            courses: courses,
            progress: [
              for (final course in courses)
                InteractiveCourseProgressSnapshot(
                  completedUnits: course.levels!.length,
                  stageIndex: 0,
                  totalUnits: course.levels!.length,
                ),
            ],
            dictionary: await repository.dictionary(language),
            concepts: await ConceptCatalogue().load(),
            scripts: (await loadWordScripts(rootBundle, language))!,
          );
          final scripted = words.where((word) => word.script != null).toList();
          // Words only ever seen in a reply option have no script yet: the
          // scripts come from the lines the lessons read aloud.
          expect(scripted.length / words.length, greaterThan(0.6));
          for (final word in scripted) {
            final stray = word.script!.runes.where(
              (c) => (c < first || c > last) && !_joiners.contains(c),
            );
            expect(stray, isEmpty, reason: '${word.word} -> ${word.script}');
          }
        },
      );
    }
  });
}

/// Allowed inside a word's script besides its own block: the zero-width
/// (non-)joiners, a space (Urdu writes کون سا as two words) and an apostrophe
/// (Assamese marks a dropped vowel, as in ক'ত "where").
const _joiners = {0x200C, 0x200D, 0x20, 0x27};
