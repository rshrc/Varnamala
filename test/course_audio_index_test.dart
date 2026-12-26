import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:words625/core/enums.dart';
import 'package:words625/courses/course_audio/course_audio_index.dart';
import 'package:words625/courses/course_audio/course_audio_site.dart';

void main() {
  group('CourseAudioSite', () {
    test('a language is served from its own site, named by its code', () {
      expect(
        CourseAudioSite.baseFor(TargetLanguage.kannada),
        'https://course-audio-kn.pages.dev/',
      );
      expect(
        CourseAudioSite.baseFor(TargetLanguage.hindi),
        'https://course-audio-hi.pages.dev/',
      );
    });

    // The recorder keys the index with CourseAudio.key in
    // tool/lib/course_audio.rb; a line that keys differently here is never
    // found, and is read by the device voice.
    test('the key trims and collapses whitespace, and nothing else', () {
      expect(
        CourseAudioSite.key('  Nimma  hesaru\tenu? '),
        'Nimma hesaru enu?',
      );
      expect(CourseAudioSite.key('Neeru'), 'Neeru', reason: 'case is kept');
      expect(CourseAudioSite.key('Oota aaytaa?'), 'Oota aaytaa?');
    });
  });

  group('CourseAudioIndex', () {
    var requests = 0;
    CourseAudioIndex indexServing(
      http.Response Function() respond, {
      DateTime Function()? clock,
    }) {
      requests = 0;
      return CourseAudioIndex(
        clock: clock,
        client: MockClient((request) async {
          requests++;
          expect(
            request.url.toString(),
            'https://course-audio-kn.pages.dev/index.json',
          );
          return respond();
        }),
      );
    }

    http.Response json(Object body) => http.Response.bytes(
      utf8.encode(jsonEncode(body)),
      200,
      headers: {'content-type': 'application/json'},
    );

    test('finds a recorded line by the text the course shows', () async {
      final index = indexServing(
        () => json({
          'files': {
            'Nimma hesaru enu?': 'a1b2c3d4e5f6.mp3',
            'neeru': '0f0f0f0f0f0f.mp3',
          },
        }),
      );
      expect(
        await index.resolve(' Nimma hesaru  enu?', TargetLanguage.kannada),
        'https://course-audio-kn.pages.dev/a1b2c3d4e5f6.mp3',
      );
      expect(
        await index.resolve('Neevu yaaru?', TargetLanguage.kannada),
        isNull,
      );
      expect(requests, 1, reason: 'the index is fetched once per language');
    });

    test('nothing is found before the index arrives', () async {
      final index = indexServing(
        () => json({
          'files': {'neeru': 'x.mp3'},
        }),
      );
      expect(index.addressOf('neeru', TargetLanguage.kannada), isNull);
      await index.load(TargetLanguage.kannada);
      expect(index.addressOf('neeru', TargetLanguage.kannada), isNotNull);
    });

    test('a language with no site yet is not asked again', () async {
      final index = indexServing(() => http.Response('not found', 404));
      expect(await index.resolve('neeru', TargetLanguage.kannada), isNull);
      expect(await index.resolve('haalu', TargetLanguage.kannada), isNull);
      expect(requests, 1);
    });

    test('a failed fetch is tried again, but not on every line', () async {
      var now = DateTime(2026, 11, 30, 12);
      final index = indexServing(
        () => http.Response('busy', 503),
        clock: () => now,
      );
      expect(await index.resolve('neeru', TargetLanguage.kannada), isNull);
      expect(await index.resolve('haalu', TargetLanguage.kannada), isNull);
      expect(requests, 1, reason: 'the next line does not ask again');
      now = now.add(CourseAudioIndex.retryAfter);
      expect(await index.resolve('neeru', TargetLanguage.kannada), isNull);
      expect(requests, 2, reason: 'a while later, it does');
    });

    test('a slow index does not hold up the tap', () async {
      final index = CourseAudioIndex(
        client: MockClient((_) async {
          await Future<void>.delayed(const Duration(seconds: 5));
          return json({'files': <String, String>{}});
        }),
      );
      final stopwatch = Stopwatch()..start();
      final found = await index.resolve(
        'neeru',
        TargetLanguage.kannada,
        patience: const Duration(milliseconds: 50),
      );
      expect(found, isNull);
      expect(stopwatch.elapsed, lessThan(const Duration(seconds: 1)));
    });
  });
}
