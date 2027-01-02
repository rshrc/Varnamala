part of 'story_rive_cast.dart';

/// Maya in Kathmandu: Tribhuvan airport, a microbus across the valley and
/// Patan Durbar Square, and the morning market at Asan Chowk. The dining room and the terrace are shared.
extension _Kathmandu on StoryRiveCast {
  bool _kathmanduSet(Canvas c) {
    final board = switch (_set) {
      'ktm_airport' => 'KtmAirport',
      'micro_bus' => 'MicroBus',
      'patan_gate' => 'PatanGate',
      'asan_chowk' => 'KtmAsan',
      _ => null,
    };
    if (board == null) return false;
    _put(c, board, 0, 0);
    return true;
  }
}
