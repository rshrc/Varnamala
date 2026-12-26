import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:words625/application/audio_controller.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Maya has a bundled sound for each reward action', () async {
    for (final action in ['spin', 'xp_spin', 'fly', 'fire', 'league_up']) {
      final data = await rootBundle.load('assets/sounds/maya_$action.mp3');
      expect(data.lengthInBytes, greaterThan(0));
    }
  });

  test('every clip is bundled, used once per shuffle and never repeated immediately', () async {
    final sounds = AnswerSounds();
    for (final (prefix, size, run) in [
      ('correct_', 16, 1),
      ('streak_', 8, 5),
    ]) {
      String? last;
      for (var round = 0; round < 50; round++) {
        final heard = <String>{};
        for (var i = 0; i < size; i++) {
          final prepared = sounds.peek(consecutive: run);
          final cue = sounds.next(consecutive: run);
          expect(cue, prepared);
          expect(cue, isNot(last));
          expect(cue, startsWith(prefix));
          expect(heard.add(cue), isTrue);
          if (round == 0) {
            expect(
              (await rootBundle.load('assets/sounds/$cue.mp3')).lengthInBytes,
              greaterThan(0),
            );
          }
          last = cue;
        }
      }
    }
  });

  test('every fifth lesson success gets a flourish and matches stay short', () {
    final sounds = AnswerSounds();
    for (var run = 1; run <= 20; run++) {
      expect(
        sounds.next(consecutive: run),
        startsWith(run % 5 == 0 ? 'streak_' : 'correct_'),
      );
      expect(sounds.next(), startsWith('correct_'));
    }
  });
}
