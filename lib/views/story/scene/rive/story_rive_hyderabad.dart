part of 'story_rive_cast.dart';

/// Simran in Hyderabad: Padma's house in Begumpet, Salim's Irani cafe, Bonalu,
/// the flood, Dasara and Sankranti, and the trip home to Ludhiana.
extension _Hyderabad on StoryRiveCast {
  bool _hyderabadSet(Canvas c) {
    final s = _set;
    if (s.startsWith('padma_house')) {
      _put(c, 'PadmaHouse', 0, 0);
      if (s.endsWith('dawn')) _put(c, 'Dawn', 0, 0);
      if (s.endsWith('rain')) {
        _put(c, 'Twilight', 0, 0);
        _put(c, 'RainClouds', 0, -8);
      }
    } else if (s.startsWith('irani_cafe')) {
      _put(c, 'IraniCafe', 0, 0);
      if (s.endsWith('night')) _put(c, 'Twilight', 0, 0);
    } else if (s.startsWith('punjab_home')) {
      _put(c, 'PunjabHome', 0, 0);
      // Saddula Bathukamma: the flower tower on its brass plate.
      if (s.endsWith('festival')) _put(c, 'BathukammaTower', 176, 136);
    } else {
      final board = switch (s) {
        'bonalu_street' => 'BonaluStreet',
        'canal_night' => 'CanalNight',
        'airport_arrivals' => 'AirportArrivals',
        'jammi_tree' => 'JammiTree',
        'dasara_stage' => 'DasaraStage',
        'muggu_lane' => 'MugguLane',
        'flower_market' => 'FlowerMarket',
        'ludhiana_hospital' => 'LudhianaHospital',
        'hyd_flood_street' => 'HydFloodStreet',
        'hyd_rain_traffic' => 'HydRainTraffic',
        'secunderabad_station' => 'SecunderabadStation',
        _ => null,
      };
      // The terraces, office, kitchen and dining room are shared.
      if (board == null) return false;
      _put(c, board, 0, 0);
    }
    return true;
  }

  /// The festival terraces: Lohri's small fire at night, Sankranti's kites.
  void _hyderabadOver(Canvas c) {
    switch (_set) {
      case 'terrace_lohri':
        _put(c, 'Twilight', 0, 0);
        _put(c, 'LohriFire', 160, 166);
      case 'terrace_kites':
        _put(c, 'Kites', 0, 4 + 3 * math.sin(t * 1.4));
    }
  }
}
