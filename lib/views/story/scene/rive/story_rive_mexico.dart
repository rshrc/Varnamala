part of 'story_rive_cast.dart';

/// Arjun en la Ciudad de México: the airport, a Coyoacán street, Doña Lupe's
/// front and kitchen, and her roof. The roof is drawn at night already, so
/// it gets no twilight on top.
extension _Mexico on StoryRiveCast {
  bool _mexicoSet(Canvas c) {
    final board = switch (_set) {
      'cdmx_airport' => 'CdmxAirport',
      'coyoacan_street' => 'CoyoacanStreet',
      'lupe_house' => 'LupeHouse',
      'lupe_kitchen' => 'LupeKitchen',
      'azotea_night' => 'Azotea',
      'azotea_day' => 'AzoteaDay',
      _ => null,
    };
    if (board == null) return false;
    _put(c, board, 0, 0);
    return true;
  }
}
