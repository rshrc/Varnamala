import 'package:flutter_test/flutter_test.dart';
import 'package:words625/courses/story.dart';
import 'package:words625/domain/story.dart';
import 'package:words625/views/story/scene/engine/story_lip_track.dart';
import 'package:words625/views/story/scene/engine/story_mouth.dart';
import 'package:words625/views/story/scene/engine/story_sound.dart';

List<StoryMouth> _mouths(String roman) => [
  for (final sound in StorySound.of(roman)) sound.mouth,
];

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('a word is spelled out in mouth shapes', () {
    expect(_mouths('amma'), [StoryMouth.a, StoryMouth.closed, StoryMouth.a]);
    expect(_mouths('aaToo'), [StoryMouth.a, StoryMouth.e, StoryMouth.o]);
    expect(_mouths('bhai'), [StoryMouth.closed, StoryMouth.a, StoryMouth.e]);
    expect(_mouths('uuru'), [StoryMouth.u, StoryMouth.e, StoryMouth.u]);
  });

  test('an accented vowel shapes the mouth like the plain one', () {
    expect(_mouths('cuánto'), _mouths('cuanto'));
    expect(_mouths('Brötchen'), _mouths('brotchen'));
  });

  test('a long vowel is held longer than a short one', () {
    expect(
      StorySound.of('aa').single.share,
      greaterThan(StorySound.of('a').single.share),
    );
  });

  test('every timed line of every story has lips that fit its words', () async {
    final repository = StoryRepository();
    var checked = 0;
    for (final series in StoryCatalogue.all) {
      for (final lang in series.tellings) {
        for (final episode in series.episodes) {
          final story = await repository.load(
            series: series.id,
            episode: episode,
            lang: lang,
          );
          for (final MapEntry(key: beat, value: line)
              in story.telling.lines.entries) {
            if (!line.isTimed) continue;
            _expectFits(line, '${series.id} $lang $episode $beat');
            checked++;
          }
        }
      }
    }
    expect(checked, greaterThan(1000));
  });
}

void _expectFits(StoryLine line, String where) {
  final cues = StoryLipTrack.of(line).cues.toList();
  expect(cues.first.ms, line.tokens.first.time!.start, reason: where);
  expect(cues.last.mouth, StoryMouth.closed, reason: '$where ends open');
  expect(cues.last.ms, lessThanOrEqualTo(line.tokens.last.time!.end));
  for (var i = 1; i < cues.length; i++) {
    expect(cues[i].ms, greaterThanOrEqualTo(cues[i - 1].ms), reason: where);
    expect(cues[i].mouth, isNot(cues[i - 1].mouth), reason: where);
  }
}
