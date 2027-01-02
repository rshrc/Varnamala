part of 'story_rive_cast.dart';

/// Anu in Hamburg: the Landungsbrücken, the stairwell in Ottensen, Emre's
/// bakery and the ward. The harbour set ends in `_rain`, so the staging
/// rains on it; the stairwell at night is the day stairwell in twilight.
extension _Hamburg on StoryRiveCast {
  bool _hamburgSet(Canvas c) {
    final board = switch (_set) {
      'hamburg_harbour_rain' => 'HamburgHarbour',
      'hamburg_stairwell' || 'hamburg_stairwell_night' => 'HamburgStairwell',
      'emre_bakery' => 'EmreBakery',
      'hamburg_ward' => 'HamburgWard',
      'hamburg_supermarket' => 'HamburgSupermarket',
      'hamburg_buergeramt' => 'HamburgBuergeramt',
      _ => null,
    };
    if (board == null) return false;
    _put(c, board, 0, 0);
    if (_set.endsWith('night')) _put(c, 'Twilight', 0, 0);
    return true;
  }
}
