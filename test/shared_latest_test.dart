import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:words625/core/shared_latest.dart';

void main() {
  late StreamController<int> source;
  late int opened;
  late SharedLatest<int> shared;

  setUp(() {
    opened = 0;
    source = StreamController<int>.broadcast();
    shared = SharedLatest(() {
      opened++;
      return source.stream;
    });
  });

  tearDown(() => source.close());

  test('every listener shares one subscription to the source', () async {
    final a = <int>[], b = <int>[];
    final first = shared.stream.listen(a.add);
    final second = shared.stream.listen(b.add);
    source.add(1);
    await pumpEventQueue();
    expect(opened, 1);
    expect(a, [1]);
    expect(b, [1]);
    await first.cancel();
    await second.cancel();
  });

  test('a late listener is handed the latest value at once', () async {
    final early = shared.stream.listen((_) {});
    source.add(7);
    await pumpEventQueue();
    expect(shared.latest, 7);

    final late = <int>[];
    final subscription = shared.stream.listen(late.add);
    await pumpEventQueue();
    expect(late, [7]);
    await early.cancel();
    await subscription.cancel();
  });

  test('a value equal to the last is not passed on', () async {
    final seen = <int>[];
    final subscription = shared.stream.listen(seen.add);
    for (final value in [3, 3, 4, 4, 3]) {
      source.add(value);
    }
    await pumpEventQueue();
    expect(seen, [3, 4, 3]);
    await subscription.cancel();
  });

  test('the source is let go with the last listener, and reopened with the '
      'last value shown first', () async {
    final first = shared.stream.listen((_) {});
    source.add(5);
    await pumpEventQueue();
    await first.cancel();
    expect(source.hasListener, isFalse);

    final seen = <int>[];
    final again = shared.stream.listen(seen.add);
    await pumpEventQueue();
    expect(opened, 2);
    expect(seen, [5]);
    source.add(6);
    await pumpEventQueue();
    expect(seen, [5, 6]);
    await again.cancel();
  });

  test('the stream is the same object every time', () {
    expect(identical(shared.stream, shared.stream), isTrue);
  });
}
