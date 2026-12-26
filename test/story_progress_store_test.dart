import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:streaming_shared_preferences/streaming_shared_preferences.dart';
import 'package:words625/courses/story.dart';

void main() {
  const order = ['s1e01', 's1e02', 's1e03'];
  late StreamingSharedPreferences preferences;
  late DateTime now;
  late StoryProgressStore store;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    debugResetStreamingSharedPreferencesInstance();
    preferences = await StreamingSharedPreferences.instance;
    // Cleared outright: the last test's background saves can land in the
    // shared instance after a reset.
    await preferences.clear();
    now = DateTime(2026, 12, 22, 9);
    store = StoryProgressStore(preferences, clock: () => now);
  });

  void later() => now = now.add(const Duration(minutes: 1));

  test('nothing to continue before an episode is opened', () {
    expect(store.resume('kn', order), isNull);
  });

  test('continues the episode last watched, at the line reached', () {
    store.reached('kn', 's1e01', line: 3, lines: 40);
    later();
    store.reached('kn', 's1e02', line: 11, lines: 36);

    final resume = store.resume('kn', order)!;
    expect(resume.episode, 's1e02');
    expect(resume.upNext, isFalse);
    expect(resume.progress!.line, 11);
    expect(resume.progress!.fraction, closeTo(12 / 36, 1e-9));
  });

  test('after an episode ends, offers the next one as up next', () {
    store.reached('kn', 's1e01', line: 39, lines: 40);
    store.finished('kn', 's1e01', lines: 40);

    final resume = store.resume('kn', order)!;
    expect(resume.episode, 's1e02');
    expect(resume.upNext, isTrue);
    expect(resume.progress, isNull);
  });

  test('up next skips episodes already finished, and ends with the series', () {
    store.finished('kn', 's1e02', lines: 30);
    later();
    store.finished('kn', 's1e01', lines: 40);
    expect(store.resume('kn', order)!.episode, 's1e03');

    later();
    store.finished('kn', 's1e03', lines: 30);
    expect(store.resume('kn', order), isNull);
  });

  test('reading a finished episode again keeps it marked finished', () {
    store.finished('kn', 's1e01', lines: 40);
    later();
    store.reached('kn', 's1e01', line: 2, lines: 40);
    expect(store.of('kn')['s1e01']!.finished, isTrue);
  });

  test('each language keeps its own place', () {
    store.reached('kn', 's1e02', line: 5, lines: 36);
    expect(store.resume('hi', order), isNull);
  });

  test('progress survives a restart', () async {
    store.reached('kn', 's1e02', line: 7, lines: 36);
    // Saving happens in the background; a restart comes long after it lands.
    await pumpEventQueue();
    final reopened = StoryProgressStore(preferences);
    final resume = reopened.resume('kn', order)!;
    expect(resume.episode, 's1e02');
    expect(resume.progress!.line, 7);
  });

  test('damaged saved progress starts afresh rather than failing', () async {
    await preferences.setString('storyProgress_kn', '{not json');
    expect(StoryProgressStore(preferences).resume('kn', order), isNull);
  });
}
