import 'dart:async';

/// One subscription to a source stream, shared by every listener, each of
/// which is handed the latest value as soon as it listens.
///
/// What a widget-facing Firestore stream should be. A stream built inside
/// `build` is a new object on every rebuild, so `StreamBuilder` cancels its
/// listener, opens another, and draws nothing (a spinner, a zero) until the
/// first snapshot comes back - on every tab switch, theme change or parent
/// rebuild. A [SharedLatest] is created once and kept: [stream] is the same
/// object every time, and [latest] is there for `StreamBuilder.initialData`,
/// so a remounted widget draws its last value in its first frame.
///
/// The source is listened to while anything listens to [stream], and let go
/// when the last listener leaves; [latest] is kept, and shown again (then
/// refreshed) when something listens next. A value equal to the last one is
/// not passed on, so a widget watching one field is not rebuilt when another
/// field of the same document changes.
class SharedLatest<T> {
  SharedLatest(this._source, {bool Function(T a, T b)? equals})
    : _equals = equals ?? _same;

  final Stream<T> Function() _source;
  final bool Function(T a, T b) _equals;
  final _listeners = <MultiStreamController<T>>{};
  StreamSubscription<T>? _subscription;
  T? _latest;
  bool _hasValue = false;

  /// Every listener's view of the source. The same object for the life of
  /// this [SharedLatest], so a `StreamBuilder` given it never resubscribes.
  late final Stream<T> stream = Stream<T>.multi(_attach, isBroadcast: true);

  /// The last value seen, or null before the first.
  T? get latest => _latest;

  bool get hasValue => _hasValue;

  void _attach(MultiStreamController<T> listener) {
    _listeners.add(listener);
    if (_hasValue) listener.add(_latest as T);
    _subscription ??= _source().listen(
      _publish,
      onError: (Object error, StackTrace stackTrace) {
        for (final each in [..._listeners]) {
          each.addError(error, stackTrace);
        }
      },
      onDone: () => _subscription = null,
    );
    listener.onCancel = () {
      _listeners.remove(listener);
      if (_listeners.isNotEmpty) return null;
      final subscription = _subscription;
      _subscription = null;
      return subscription?.cancel();
    };
  }

  void _publish(T value) {
    if (_hasValue && _equals(_latest as T, value)) return;
    _latest = value;
    _hasValue = true;
    for (final each in [..._listeners]) {
      each.add(value);
    }
  }

  static bool _same(Object? a, Object? b) => a == b;
}
