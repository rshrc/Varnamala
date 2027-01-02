part of 'story_rive_cast.dart';

/// Meera in Kochi: the old jetty and the new one, Vypin, the lane, Naseema's
/// blue door, Anu's print shop, and the bags and papers the story turns on.
extension _Kochi on StoryRiveCast {
  bool _kochiSet(Canvas c) {
    final s = _set;
    if (s.startsWith('kochi_jetty')) {
      _put(c, 'KochiJetty', 0, 0);
      if (s == 'kochi_jetty') _put(c, 'Ferry', 214, 138, .9);
    } else if (s == 'kochi_new_jetty') {
      _put(c, 'KochiNewJetty', 0, 0);
      _put(c, 'Ferry', 120, 140, .9);
    } else if (s == 'vypin_jetty') {
      _put(c, 'VypinJetty', 0, 0);
    } else if (s.startsWith('kochi_lane')) {
      _put(c, 'KochiLane', 0, 0);
      if (wet) _put(c, 'Twilight', 0, 0);
    } else if (s.startsWith('kochi_blue_door')) {
      _put(c, 'BlueDoor', 0, 0);
      if (s.endsWith('open') || _effects['door'] == 'open') {
        _put(c, 'BlueDoorOpen', 165, 115);
      }
      if (s.endsWith('moving')) _put(c, 'MovingBoxes', 262, 164, .9);
    } else if (s == 'kochi_printshop') {
      _put(c, 'PrintShop', 0, 0);
    } else {
      return false;
    }
    if (_has('rain')) _put(c, 'RainClouds', 0, -8);
    return true;
  }

  void _kochiFront(Canvas c) {
    final xs = {for (final p in panel.characters) p.id: p.x * 400};
    if (xs.isEmpty) return;
    for (final p in panel.props) {
      final board = switch (p.asset) {
        'prop.kochi_blue_bag' => 'BlueBag',
        'prop.kochi_red_bag' => 'RedBag',
        'prop.kochi_door_photo' => 'DoorPhoto',
        'prop.kochi_letter' => 'Letter',
        'prop.kochi_notice' => 'KochiNotice',
        'prop.kochi_route_map' => 'RouteMap',
        'prop.kochi_wet_route_map' => 'WetRouteMap',
        _ => null,
      };
      if (board == null) continue;
      final owner = p.attach?.split('.').first;
      final x = xs[owner] ?? xs.values.first;
      if (board.endsWith('Bag')) {
        // A bag rests on the ground at its owner's feet.
        _put(c, board, x + 8, 198, .8);
      } else if (board == 'KochiNotice' && owner == null) {
        // A notice is pinned up between the two speakers: to the jetty's
        // signpost, or to the door or wall in the middle of the set.
        if (_set.startsWith('kochi_jetty')) {
          _put(c, board, 346, 128, .8);
        } else {
          _put(c, board, 186, 122, .9);
        }
      } else {
        // Papers are held up at chest height.
        _put(c, board, x + 10, 150, .75);
      }
    }
  }
}
