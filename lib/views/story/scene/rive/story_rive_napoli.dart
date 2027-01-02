part of 'story_rive_cast.dart';

/// Rohan a Napoli: a vico in the Quartieri Spagnoli, Salvatore's bar and
/// Maestro Gennaro's pizzeria, which after closing is the same room in
/// twilight. Whoever sits in the pizzeria (Nonna Titina) gets a chair.
extension _Napoli on StoryRiveCast {
  bool _napoliSet(Canvas c) {
    final board = switch (_set) {
      'napoli_street' => 'NapoliStreet',
      'salvatore_bar' => 'SalvatoreBar',
      'pizzeria' || 'pizzeria_night' => 'Pizzeria',
      _ => null,
    };
    if (board == null) return false;
    _put(c, board, 0, 0);
    if (board == 'Pizzeria') {
      for (final p in panel.characters) {
        // A seated figure's middle sits ten units right of its mark.
        if (p.pose == 'sitting') _put(c, 'NapoliChair', p.x * 400 - 22, 156);
      }
    }
    if (_set.endsWith('night')) _put(c, 'Twilight', 0, 0);
    return true;
  }
}
