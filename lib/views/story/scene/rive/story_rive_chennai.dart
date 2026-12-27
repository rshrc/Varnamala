part of 'story_rive_cast.dart';

/// Scenery that belongs to one series. Dev's city is drawn by the shared
/// staging; Riya's Chennai adds the station, Lakshmi aunty's house, the
/// vegetable corner, the library and the cinema, and its own props.
extension _SeriesScenery on StoryRiveCast {
  bool get _dev => scene.series == 'dev-in-the-city';
  bool get _chennai => scene.series == 'riya-in-chennai';

  String? get _kolam {
    for (final p in panel.props) {
      if (p.id == 'kolam') return p.asset.substring(5);
    }
    return null;
  }

  /// Draws the backdrop when the series has its own; false leaves it to the
  /// shared staging.
  bool _seriesSet(Canvas c) {
    if (!_chennai) return false;
    final s = _set;
    if (s == 'chennai_central') {
      _put(c, 'ChennaiCentral', 0, 0);
    } else if (s.startsWith('aunty_house')) {
      _put(c, 'AuntyHouse', 0, 0);
      if (s.endsWith('pongal')) _put(c, 'PongalPot', 300, 168, 1.1);
      if (s.endsWith('dawn')) _put(c, 'Dawn', 0, 0);
      if (s.endsWith('night') || s.endsWith('rain')) {
        _put(c, 'Twilight', 0, 0);
      }
    } else if (s == 'veg_corner') {
      _put(c, 'ChennaiCorner', 0, 0);
      final seller = panel.characters.where((p) => p.pose == 'selling');
      if (seller.isNotEmpty) {
        _put(c, 'VegUmbrella', seller.first.x * 400 - 100, 46, .8);
      }
    } else if (s == 'cricket_lane') {
      _put(c, 'ChennaiCorner', 0, 0);
    } else if (s.startsWith('chennai_library')) {
      _put(c, 'Library', 0, 0);
      if (s.endsWith('closed') || s.endsWith('wet')) {
        _put(c, 'Twilight', 0, 0);
      }
    } else if (s == 'cinema') {
      _put(c, 'Cinema', 0, 0);
    } else {
      return false;
    }
    if (_effects['power'] == 'cut') _put(c, 'Twilight', 0, 0);
    return true;
  }

  /// Props drawn over the cast: the kolam on the step, cinema seats, the
  /// vegetable heaps, the signal and the kite.
  void _seriesFront(Canvas c) {
    if (!_chennai) return;
    final kolam = _kolam;
    if (kolam != null) {
      final cue = _effects['kolam'];
      final crooked =
          kolam == 'kolam_crooked' || (cue == 'smudge' && _age('kolam') > .3);
      final name = cue == 'fix'
          ? 'Kolam'
          : crooked
          ? 'KolamCrooked'
          : kolam == 'kolam_blank' && cue != 'draw'
          ? 'KolamDots'
          : 'Kolam';
      final grow = cue == 'draw' ? _age('kolam').clamp(0.0, 1.5) / 1.5 : 1.0;
      _put(c, 'KolamDots', 152, 222, 1.3);
      if (name != 'KolamDots') {
        _put(c, name, 152 + 49 * (1 - grow), 222 + 22 * (1 - grow), 1.3 * grow);
      }
    }
    if (_has('signal')) {
      _put(
        c,
        _effects['signal'] == 'go_green' ? 'SignalGo' : 'Signal',
        24,
        82,
        1.05,
      );
    }
    for (final p in panel.characters) {
      final x = p.x * 400;
      switch (p.pose) {
        case 'in_cinema':
          _put(c, 'CinemaSeats', 0, 212, 1, 0, 1.1);
        case 'selling':
          _put(c, 'VegHeaps', x - 100, 168, .62);
        case 'standing_rasam':
          _put(c, 'Meal', x - 9, 165, .6);
        case 'flying_kite':
          final kite = Offset(x + 70 + 6 * math.sin(t * 1.3), 18);
          c.drawLine(
            Offset(x + 18, 150),
            kite + const Offset(20, 60),
            Paint()
              ..color = const Color(0x99FFFFFF)
              ..strokeWidth = 1,
          );
          _put(c, 'Kite', kite.dx, kite.dy, .9, .12 * math.sin(t * 1.7));
      }
    }
  }
}
