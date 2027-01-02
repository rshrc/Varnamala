part of 'story_rive_cast.dart';

/// Kabir in Guwahati: the station and the lanes in the monsoon, and the
/// ghat on the Brahmaputra. The rain
/// itself falls from the shared staging, because both set names end in
/// `_rain`; the PG, the dining room and the terrace are shared.
extension _Guwahati on StoryRiveCast {
  bool _guwahatiSet(Canvas c) {
    final s = _set;
    final board = s.startsWith('guwahati_station')
        ? 'GuwahatiStation'
        : s.startsWith('guwahati_lane')
        ? 'GuwahatiLane'
        : s.startsWith('guwahati_ghat')
        ? 'GuwahatiGhat'
        : null;
    if (board == null) return false;
    _put(c, board, 0, 0);
    return true;
  }
}
