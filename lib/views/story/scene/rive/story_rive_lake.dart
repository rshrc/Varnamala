part of 'story_rive_cast.dart';

/// Fixed shore and stage geometry. The same clock drives ambient motion,
/// word-linked cues and the optional tap reactions.
extension _LakeSeason on StoryRiveCast {
  bool get lake => _set == 'lake_dawn' || _set == 'lake_night';
  bool get fair => _set == 'fair';
  bool get hall => _set == 'hall';
  bool get _restored => scene.id == 's2e10';
  bool get _bench => panel.characters.any((p) => p.pose == 'sitting');

  void _waterfront(Canvas c) {
    _put(c, night ? 'Moonrise' : 'FirstLight', 0, 0);
    if (!night) {
      _put(c, 'Cloud', (t * 4 + 150) % 500 - 92, 17, .7);
      _put(c, 'Crane', 281, 17, .68);
    }
    _put(c, 'Shore', 0, 0);
    if (!_restored) {
      for (var i = 0; i < 3; i++) {
        final x =
            (t * 8 +
                    155 * i +
                    120 +
                    (_age('foam') < 2
                        ? 8 * math.sin(math.pi * _age('foam') / 2)
                        : 0)) %
                490 -
            90;
        _put(c, 'Foam', x, 110 + 17.0 * i + math.sin(t * 2 + i) * 2, .78);
      }
      _put(c, 'Sample', 335, 148, .38, 1.9);
    }
    if (night) _put(c, 'Twilight', 0, 0);
    if (_bench) _put(c, 'Bench', 169, 153);
    if (_has('ash')) {
      _put(c, 'Pool', 241, 164, 1.15, 0, 1.6);
      _put(c, 'Pool', 276, 179, .55);
    }
    if (_has('pipe')) {
      _put(c, 'Pipe', 318, 75);
      if (_effects.containsKey('pipe')) {
        _put(c, 'Runoff', 278, 111, 1, 0, 1 + .07 * math.sin(9 * t));
      }
    }
    if (_has('marigolds')) {
      final progress = _effects.containsKey('marigolds')
          ? (_age('marigolds') / 1.6).clamp(0.0, 1.0)
          : 0;
      for (var i = 0; i < 3; i++) {
        _put(
          c,
          'Flower',
          155 - 54 * progress + i * 12 + progress * math.sin(t + i) * 4,
          177 - 39 * progress - 28 * math.sin(math.pi * progress) + i % 2 * 5,
          .53,
        );
      }
    }
    if (_has('birds') && _effects.containsKey('birds')) {
      for (var i = 0; i < 3; i++) {
        final p = (_age('birds') * .6 - i * .18).clamp(0.0, 1.0);
        _put(
          c,
          'Heron',
          420 - p * (188 - i * 45),
          (-32 + (141 + i % 2 * 14) * p) + 2 * math.sin(t * 2 + i),
          .61 + i * .07,
        );
      }
    }
  }

  void _fairground(Canvas c) {
    _put(c, 'Moonrise', 0, 0);
    _put(c, 'Sanctum', 141, 25);
    _put(c, 'Road', 0, 160);
    for (final x in [-68.0, 302.0]) {
      _put(c, 'Counter', x, 137);
      _put(c, 'Peanuts', x + 17, 90, .8);
      _put(c, 'Peanuts', x + 89, 99, .65);
      _put(c, 'Awning', x - 15, 42, .54);
    }
    for (var i = 0; i < 8; i++) {
      _put(
        c,
        'Lantern',
        12.0 + 50 * i,
        0,
        .72,
        .1 * math.sin(t * 2 + i),
        .68 + .22 * math.sin(i * .85).abs(),
      );
    }
  }

  void _hearing(Canvas c) {
    _put(c, 'Hearing', 0, 0);
    _put(c, 'Window', 90, 20, .76);
    _put(c, 'Cupboard', -5, 58, .62, 0, 1.73);
    for (var i = 0; i < 3; i++) {
      _put(c, 'SweetBox', 8.0 + 4 * i, 40.0 - 12 * i, .82, 0, .55);
    }
    _put(c, 'Fan', 166, 1, 1, .21, .46);
    _put(c, 'Officer', 301, 91);
  }

  void _lakeForeground(Canvas c) {
    if (_has('notice'))
      _put(
        c,
        'Notice',
        282,
        76,
        1,
        _age('notice') < 2 ? 0.07 * math.sin(t * 10) : 0,
      );
    if (_has('sacks')) {
      _put(c, 'Sack', 337, 163);
      _put(c, 'Sack', 310, 184, .79, -.12);
    }
    if (_has('vessels')) _put(c, 'Cooker', 191, 193, .89);
    if (_has('bottle')) {
      final tested = _effects.containsKey('bottle');
      final age = _age('bottle');
      _put(c, 'Sample', 141, 199, .84);
      if (tested) {
        if (age < .4) {
          _put(c, 'Drop', 153, 171 + age * 100, .97);
        } else {
          _put(c, 'Reagent', 145, 218, .84);
        }
      }
    }
    if (hall) {
      _put(c, 'Mic', 264, 137, .7, .36);
      _put(c, 'Podium', 208, 173, 1, 0, .80);
    }
    if (_has('fire') && _effects.containsKey('fire')) {
      for (var i = 0; i < 7; i++) {
        final scale = 1 + .44 * math.sin(t * 6 + i);
        _put(c, 'Flame', 253.0 + i * 12, 138 - 30 * scale, .9, 0, scale);
      }
    }
    for (final p in panel.characters) {
      if (p.pose == 'standing_jar') _put(c, 'Jar', 400 * p.x - 29, 174, .75);
    }
  }

  bool _lakeTap(Offset p) {
    if (lake) {
      if (_has('bottle') && (p - const Offset(154, 217)).distance < 29) {
        _trigger('bottle', 'test', 1);
      } else if (_has('notice') && p.dx > 280 && p.dy > 70 && p.dy < 190) {
        _trigger('notice', 'flutter', 1);
      } else if (p.dy > 103 && p.dy < 158) {
        if (_has('birds')) {
          _trigger('birds', 'arrive', 2);
        } else if (_has('pipe') && p.dx > 275) {
          _trigger('pipe', 'pour', 1);
        } else if (!_restored) {
          _trigger('foam', 'drift', 2);
        } else {
          return false;
        }
      } else {
        return false;
      }
      return true;
    }
    if ((fair || hall) && p.dy > 225) {
      _trigger('crowd', 'clap', 1);
      return true;
    }
    return false;
  }
}
