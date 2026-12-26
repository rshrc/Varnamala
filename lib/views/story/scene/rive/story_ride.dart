import 'dart:math' as math;

/// A ride in the auto. The auto keeps its place in the picture and the street
/// slides past it, to the right, because the auto drives to the left.
class StoryRide {
  StoryRide({required this.pace, this.stopsAt});

  /// The road's speed in a dry street, in panel units a second.
  static const cruise = 95.0;

  /// How far off its resting place a hoarding is out of sight.
  static const _away = 280.0;

  /// The last stretch before a stop, over which the auto slows down.
  static const _braking = 90.0;

  final double pace;

  /// The line that brings the hoarding into view and the auto to a stop
  /// beside it. Null for a street where hoardings simply go by.
  final String? stopsAt;

  /// How far the road has gone by.
  double road = 0;

  /// What is left before the stop; null while no stop is coming.
  double? _toStop;

  /// The city is further off, so it goes by more slowly.
  double get city => road * .24;

  /// How far the hoarding stands from its resting place.
  double get hoarding =>
      stopsAt == null ? (road + _away) % 1500 - _away : -(_toStop ?? _away);

  bool get stopped => _toStop == 0;

  /// The auto's small shake on the road, still when it stands.
  double get shake => stopped ? 0 : -math.sin(road * .13).abs();

  /// Starts pulling up, or drives on when the reader has gone back.
  void pullUp({required bool stopping}) =>
      _toStop = stopping ? _toStop ?? _away : null;

  void advance(double dt) {
    final left = _toStop;
    if (left == 0) return;
    final slowing = left == null
        ? 1.0
        : math.sqrt(math.min(1, left / _braking));
    var step = cruise * pace * math.max(slowing, .06) * dt;
    if (left != null) {
      step = math.min(step, left);
      _toStop = left - step;
    }
    road += step;
  }
}
