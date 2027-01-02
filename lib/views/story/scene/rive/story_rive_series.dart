part of 'story_rive_cast.dart';

/// Which series a panel belongs to. Dev's city is drawn by the shared
/// staging; every other series draws its own places and props, and falls
/// back to the shared sets (the PG, the office, the kitchen) it borrows.
extension _Series on StoryRiveCast {
  bool get _dev => scene.series == 'dev-in-the-city';

  /// Draws the backdrop when the series has its own; false leaves it to the
  /// shared staging.
  bool _seriesSet(Canvas c) {
    final drawn = switch (scene.series) {
      'riya-in-chennai' => _chennaiSet(c),
      'meera-in-kochi' => _kochiSet(c),
      'sourav-in-bhubaneswar' => _odishaSet(c),
      'simran-in-hyderabad' => _hyderabadSet(c),
      'kabir-in-guwahati' => _guwahatiSet(c),
      'maya-in-kathmandu' => _kathmanduSet(c),
      'ek-lafz-roz' => _mumbaiSet(c),
      'arjun-en-cdmx' => _mexicoSet(c),
      'anu-in-hamburg' => _hamburgSet(c),
      'rohan-a-napoli' => _napoliSet(c),
      _ => false,
    };
    if (drawn && _effects['power'] == 'cut') _put(c, 'Twilight', 0, 0);
    return drawn;
  }

  /// What a series lays over a backdrop, its own or a shared one, before the
  /// cast steps on.
  void _seriesOver(Canvas c) {
    if (scene.series == 'simran-in-hyderabad') _hyderabadOver(c);
  }

  /// Props a series draws over its cast.
  void _seriesFront(Canvas c) {
    switch (scene.series) {
      case 'riya-in-chennai':
        _chennaiFront(c);
      case 'meera-in-kochi':
        _kochiFront(c);
    }
  }

  /// The asset name of the panel's prop [id], without its `prop.` prefix.
  String? _propAsset(String id) {
    for (final p in panel.props) {
      if (p.id == id) return p.asset.substring(5);
    }
    return null;
  }
}
