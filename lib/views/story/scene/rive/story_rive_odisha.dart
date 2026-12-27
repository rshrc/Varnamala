part of 'story_rive_cast.dart';

/// Sourav in Bhubaneswar: Sarojini mausi's house, the station, Hari's
/// dahibara cart, Kalinga Stadium, the ghats, Raja, Puri, Bali Jatra and
/// Cuttack.
extension _Odisha on StoryRiveCast {
  bool _odishaSet(Canvas c) {
    final s = _set;
    if (s.startsWith('aunty_house')) {
      _put(c, 'OdiaHouse', 0, 0);
      if (s.endsWith('dawn')) _put(c, 'Dawn', 0, 0);
    } else if (s == 'storm_morning') {
      _put(c, 'OdiaHouse', 0, 0);
      _put(c, 'Twilight', 0, 0);
      _put(c, 'RainClouds', 0, -8);
    } else if (s == 'cuttack_home_night' || s == 'home_dining_night') {
      // The shared dining room, after dark.
      _put(c, 'House', 0, 0);
      _put(c, 'Lamp', 162, 0);
      _put(c, 'Window', 38, 32, .9);
      _put(c, 'Cupboard', 246, 121);
      _put(c, 'Twilight', 0, 0);
    } else if (s == 'river_ghat_dawn' || s == 'mahanadi_ghat') {
      _put(c, 'RiverGhat', 0, 0);
      if (s.endsWith('dawn')) _put(c, 'Dawn', 0, 0);
    } else {
      final board = switch (s) {
        'bbsr_station' => 'BbsrStation',
        'dahibara_cart' => 'DahibaraCart',
        'kalinga_stadium' => 'KalingaStadium',
        'raja_swing' => 'RajaSwing',
        'puri_crowd' => 'PuriCrowd',
        'puri_beach' => 'PuriBeach',
        'bali_jatra' => 'BaliJatra',
        'cuttack_pandal' => 'CuttackPandal',
        'rath_khala' => 'RathKhala',
        'fish_market' => 'FishMarket',
        'cuttack_street' => 'CuttackStreet',
        'mo_bus' => 'MoBus',
        _ => null,
      };
      // The terrace, the office, the kitchen and the dining room are shared.
      if (board == null) return false;
      _put(c, board, 0, 0);
    }
    return true;
  }
}
