part of 'story_rive_cast.dart';

/// One Word a Day: Rustom's Irani cafe, and Ameer Jafri's gate and study in
/// Juhu. The gate is outdoors and its set ends in `_rain`, so the staging
/// rains on it; the cafe and the study are indoors, and their monsoon is
/// drawn in the windows.
extension _Mumbai on StoryRiveCast {
  bool _mumbaiSet(Canvas c) {
    final board = switch (_set) {
      // Not the Hyderabad `IraniCafe`: that one looks out on the Charminar.
      'irani_cafe' => 'JuhuCafe',
      'juhu_gate_rain' => 'JuhuGate',
      'juhu_study' => 'JuhuStudy',
      _ => null,
    };
    if (board == null) return false;
    _put(c, board, 0, 0);
    return true;
  }
}
