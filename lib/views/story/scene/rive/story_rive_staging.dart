part of 'story_rive_cast.dart';

extension _Staging on StoryRiveCast {
  double get t => reducedMotion ? 0 : _time;
  void _place(StoryPlacement p) {
    final pose = p.pose;
    if (pose == 'in_auto_back') return;
    final x = switch ((scene.id, panel.id, p.id)) {
      ('s2e04', 'p3', 'priya') => 104.0,
      ('s2e04', 'p3', 'amma') => 180.0,
      ('s2e06', 'p3', 'priya') => 115.0,
      _ => p.x * 400,
    };

    if (pose.startsWith('in_auto')) {
      final turned = pose == 'in_auto_turned';
      final passenger = panel.characters
          .where((q) => q.pose == 'in_auto_back')
          .firstOrNull
          ?.id;
      final stage = StoryRiveStage.auto(
        _file,
        x: x + 19,
        driver: p.id,
        passenger: passenger,
        driverTurned: turned,
      )!;
      stage.set('_previewBackdrop', false);
      stage.settle();
      actors[p.id] = StoryRiveDriver(
        actorId: p.id,
        stage: stage,
        headHeight: 100,
        turned: turned,
        position: Offset(x - 5, 220),
      );
      if (passenger != null) {
        actors[passenger] = StoryRiveActor(
          actorId: passenger,
          stage: stage,
          controls: const StoryRiveControls.passenger(),
          headHeight: 100,
          position: Offset(x + 61, 220),
        );
      }
      return;
    }
    if (p.id == 'cow') {
      _cow = StoryRiveStage.open(
        _file,
        'Cow',
        at: Offset(x, 236),
        origin: const Offset(300, 430),
        zoom: .2,
        mirrored: x > 200,
      );
      return;
    }
    final seat =
        pose.startsWith('on_bed') || pose == 'sitting' || pose == 'in_cinema';
    final floor = pose == 'floor_meal' || pose == 'selling' || pose == 'kolam';
    final action = switch (pose) {
      'arms_crossed' => 'arms_folded',
      'asleep' => 'sleep',
      'in_bed' => 'wake',
      'standing_comics' => 'read_book',
      'on_bed_phone' || 'standing_phone' => 'check_phone',
      'standing' when p.id == 'boss' => 'arms_folded',
      _ => 'idle',
    };
    final y = switch (pose) {
      'on_stage' => 194.0,
      'behind_counter' => 219.0,
      _ => 232.0,
    };
    final stage = StoryRiveStage.person(
      _file,
      character: p.id,
      x: x,
      ground: y,
      facingRight: panel.characters.length == 2 && scene.id.startsWith('s2')
          ? p.x < panel.characters.firstWhere((q) => q.id != p.id).x
          : x < 200,
      look: {
        'action': action,
        'stance': seat
            ? 'chair'
            : floor
            ? 'floor'
            : 'stand',
        'bag': pose == 'standing_bag' ? 'held' : 'none',
        'hasBackpack': false,
        'hasCard': false,
        '_previewBackdrop': false,
        'hasChair': false,
        'hasPhone': pose.endsWith('_phone'),
        'hasLaptop': false,
        'fingers': 5,
        'mouth': 'closed',
      },
    )!;
    actors[p.id] = StoryRiveActor(
      actorId: p.id,
      stage: stage,
      controls: const StoryRiveControls.person(),
      restAction: action,
      headHeight:
          stage.zoom *
          (floor
              ? 510
              : seat
              ? 580
              : 700),
      position: Offset(x, y),
    );
  }

  void _put(
    Canvas c,
    String name,
    double x,
    double y, [
    double scale = 1,
    double angle = 0,
    double? sy,
  ]) {
    final b = _boards.putIfAbsent(name, () => _file.artboard(name)!);
    c.save();
    c.translate(x, y);
    c.scale(scale, sy ?? scale);
    if (angle != 0) {
      c.translate(b.width / 2, b.height / 2);
      c.rotate(angle);
      c.translate(-b.width / 2, -b.height / 2);
    }
    drawBoard(c, b);
    c.restore();
  }

  void _burst(Canvas c, double x, double y, double radius) {
    for (var i = 0; i < 10; i++) {
      final a = i * math.pi / 5 + t * .3;
      final s = radius / 56;
      _put(
        c,
        'Ray',
        x + math.sin(a) * radius - s * 2.5,
        y - math.cos(a) * radius - s * 10,
        s,
        a,
      );
    }
  }

  bool get festival => _set.endsWith('festival');
  bool get night => festival || _set.endsWith('night');
  bool get roof => _set.startsWith('terrace');
  bool get gate => _set.startsWith('pg_door');
  bool get room => _set.startsWith('pg_room');
  bool get office => _set == 'office' || _set == 'meeting_room';
  bool get kitchen => _set == 'kitchen';

  /// Somebody works the stove from behind the counter. Otherwise the counter
  /// stands against the wall, behind whoever is in the kitchen.
  bool get _cooking => panel.characters.any((p) => p.pose == 'cooking');
  bool get stall => _set == 'chai_stall';
  bool get _chaiwala => panel.characters.any((p) => p.id == 'chaiwala');
  bool get ward => _set == 'ward_meeting';
  bool get wet => _set == 'flood' || _set.endsWith('rain');
  bool _hit(Offset p) {
    if (_lakeTap(p)) return true;
    bool near(double x, double y, double r) => (Offset(x, y) - p).distance < r;
    if (_portraits.isNotEmpty && near(200, 40, 55)) {
      _trigger('poster', 'reveal', 1);
    } else if (room && near(200, 29, 44)) {
      _trigger('fan', 'spin', 2);
    } else if (stall && near(218, 171, 55)) {
      _trigger('chaiwala', 'pour', 2);
    } else if (kitchen && near(310, 169, 44)) {
      _trigger('cooker', 'whistle', 2);
    } else if (festival && p.dy < 80) {
      _trigger('fireworks', 'burst', 2);
    } else if (_has('wicket') && near(290, 200, 35)) {
      _trigger('ball', 'bowled', 1);
    } else if (office && near(200, 40, 45)) {
      _trigger('screen', 'chart', 1);
    } else if (ward && near(300, 132, 36)) {
      _trigger('mic', 'squeal', 1);
    } else if ((gate || roof || _set == 'home_dining') && near(368, 160, 33)) {
      _trigger('plant', 'shake', 1);
    } else if ((_set == 'street_auto' || wet) && near(95, 34, 50)) {
      _trigger('rain', 'start', 2);
    } else {
      return false;
    }
    return true;
  }

  void _stallCounter(Canvas c) {
    _put(c, 'Counter', 141, 178, .91, 0, 1);
    for (var i = 0; i < 3; i++) {
      _put(c, 'Tea', 153 + i * 23.0, 157, .72);
    }
    _put(c, 'Kettle', 240, 135, .76);
    _put(c, 'Cloud', 247, 119 + 5 * math.sin(t * 3), .4);
  }

  void _kitchenCounter(Canvas c) {
    _put(c, 'Counter', 228, 184, 1);
    if (_effects['stove'] != 'out') {
      _put(c, 'Flame', 258, 164, .85 + .08 * math.sin(t * 12));
    }
    _put(
      c,
      'Cooker',
      244,
      142,
      .79,
      _age('cooker') < 1.6 ? 0.08 * math.sin(34 * t) : 0,
    );
    if (_age('cooker') < 2) {
      _put(c, 'Cloud', 232, 118 - _age('cooker') * 32, .76);
    }
  }

  void _back(Canvas c) {
    if (lake) {
      _waterfront(c);
      return;
    }
    if (fair) {
      _fairground(c);
      return;
    }
    if (hall) {
      _hearing(c);
      return;
    }
    final interior =
        room || kitchen || _set == 'home_dining' || (gate && !festival);
    if (_seriesSet(c)) {
      // The series draws its own scenery.
    } else if (office) {
      _put(c, 'Office', 0, 0);
      _put(c, 'Cupboard', -32, 122);
      _put(c, 'Plant', 360, 137, .75);
      _put(c, 'Clock', 31, 49, .72);
      if (_has('screen') || _age('screen') < 1.8) {
        _put(
          c,
          'Display',
          137,
          7,
          .84,
          _effects['screen'] == 'crash' ? 0.1 : 0,
        );
        if (_effects['screen'] == 'crash') {
          _put(c, 'Twilight', 137, 7, .31, 0, .26);
        }
        if (_age('screen') < .7) _burst(c, 200, 39, 38);
      }
    } else if (interior) {
      _put(c, 'House', 0, 0);
      if (gate) {
        _put(c, 'Door', 192, 3, .98);
        _put(c, 'Window', 26, 38, .8);
        _put(c, 'Lamp', 129, 0, .75);
      } else if (room) {
        _put(c, 'Window', 35, 38);
        _put(c, 'Cupboard', 280, 125);
        _put(c, 'Plant', 343, 61, .73);
        if (panel.characters.first.pose.startsWith('on_bed')) {
          _put(c, 'Bed', 124, 138, 1.2);
        }
      } else {
        _put(c, 'Lamp', 162, 0);
        _put(c, 'Window', 38, 32, .9);
        _put(c, 'Cupboard', 246, 121);
        if (kitchen) _put(c, 'Cupboard', 240, 4, 1, 0, .75);
      }
      if (night || wet || _effects['power'] == 'cut') _put(c, 'Twilight', 0, 0);
      if (_effects['power'] == 'cut') _put(c, 'Twilight', 0, 0);
      if (!room && !kitchen) {
        _put(
          c,
          'Plant',
          344,
          119,
          1,
          _age('plant') < 1 ? 0.12 * math.sin(18 * t) : 0,
        );
      }
    } else {
      if (ride != null) {
        _streetBack(c);
      } else {
        _put(c, night ? 'Moonrise' : 'Skyline', 0, 0);
        if (!night) _put(c, 'Cloud', ((t * 9 + 112) % 500) - 92, 21);
      }
      // The crane lowering the sweet box is Dev's story; other terraces stay clear.
      if (roof && !night && _dev) {
        _put(c, 'Crane', 8, 16, .87);
        final dx = 9 * math.sin(t * (_age('crane') < 2 ? 4 : 1));
        _put(c, 'Ray', 104 + dx / 2, 32, 1, -dx / 42, 2);
        _put(c, 'SweetBox', 91 + dx, 69, .56);
      }
      if (ride == null) {
        _put(c, roof || gate ? 'Roof' : 'Road', 0, roof || gate ? 138 : 160);
      }
      if (roof || gate) {
        _put(
          c,
          'Plant',
          344,
          128,
          1,
          _age('plant') < 1 ? 0.12 * math.sin(18 * t) : 0,
        );
      }
      if (gate) _put(c, 'Door', 208, 18, .92);
      if (stall) {
        _put(c, 'Awning', 0, 0);
        _put(c, 'Lamp', 136, 44, .62);
        // Without the chaiwala behind it, the counter stands behind the
        // customers rather than over their faces.
        if (!_chaiwala) _stallCounter(c);
      }
      if (ward) {
        _put(c, 'Awning', 203, 0, .6);
        _put(c, 'Counter', 200, 192, 1.2);
      }
      if (wet || _effects.containsKey('rain')) _put(c, 'Twilight', 0, 0);
    }
    if (kitchen && !_cooking) _kitchenCounter(c);
    _seriesOver(c);
    if (festival) {
      for (var i = 0; i < 16; i++) {
        final y = 7 + 14 * math.sin(i * .54).abs();
        _put(c, 'Ray', 10.0 + 25 * i, y, .9, 0, .35);
        _put(
          c,
          (i + (t * (_age('lights') < 2 ? 6 : 2)).floor()).isEven
              ? 'Ball'
              : 'Flame',
          6.0 + 25 * i,
          y + 4,
          .65,
        );
      }
      for (var i = 0; i < 3; i++) {
        final r = (t * .64 + i * .34) % 1;
        if (r < .86) _burst(c, 65.0 + i * 130, 54 + (i % 2) * 17, 9 + 39 * r);
      }
      if (_age('fireworks') < 1.4) {
        _burst(c, 288, 75, 15 + _age('fireworks') * 33);
      }
    }
    if (_has('tanker')) _put(c, 'Tanker', 248, 121, .93);
    if (_has('fan')) {
      _put(c, 'Fan', 149, 6, 1, (_age('fan') < 2 ? 7 : 1.3) * t, .45);
      if (_age('fan') < .9) _burst(c, 200, 30, 30);
    }
    if (_has('clock')) {
      _put(
        c,
        'Clock',
        280,
        76,
        .88,
        _age('clock') < 1.6 ? 0.24 * math.sin(t * 27) : 0,
      );
    }
    if (_has('pothole')) _potholeGoesBy(c);
    if (_portraits.isNotEmpty) {
      c.save();
      if (!reducedMotion) c.translate(ride?.hoarding ?? 0, 0);
      if (_age('poster') < 0.5 && !reducedMotion) {
        c.translate(0, -95 * (1 - _age('poster').clamp(0.0, 0.5) * 2));
      }
      _put(c, 'Hoarding', 126, 5);
      c.clipRect(const Rect.fromLTWH(132, 10, 136, 60));
      for (final portrait in _portraits) {
        portrait.draw(c);
      }
      c.restore();
    }

    if (_has('cart')) {
      _put(c, 'Counter', 0, 169, .6);
      _put(c, 'Wheel', 10, 214, .8);
      _put(c, 'Wheel', 70, 214, .8);
      for (var i = 0; i < 4; i++) {
        _put(c, 'Corn', 15.0 + i * 19, 139, .64, .2);
      }
    }
  }

  void _offset(Canvas c, StoryRiveStage s) {
    if (_age('pothole') < .6) {
      c.translate(0, -12 * math.sin(_age('pothole') * 5));
    }
    if (ride != null && s == _driver.stage) {
      c.translate(0, ride!.shake + _rearWheel);
    }
    for (final a in actors.values) {
      if (a.stage == s) _swing(c, a);
      if (a.stage == s &&
          _effects[a.actorId] == 'approach' &&
          _age(a.actorId) < 1.5) {
        c.translate(math.sin(_age(a.actorId) * 2.1) * 17, 0);
      }
    }
  }

  void _front(Canvas c) {
    if (_dev && scene.id.startsWith('s2')) _lakeForeground(c);
    _seriesFront(c);
    if (stall && _chaiwala) _stallCounter(c);
    if (kitchen && _cooking) _kitchenCounter(c);
    if (_has('table')) _put(c, 'Counter', 105, 208, 1.1);
    if (_has('candle')) {
      _put(c, 'Ray', 205, 206, 1.7);
      if (_effects['candle'] == 'light') {
        _put(c, 'Flame', 202, 186, .72 + .04 * math.sin(t * 8));
      }
    }
    if (_has('spare')) _put(c, 'Gas', 111, 176, .93);
    if (_has('cylinder')) _roofRack(c);
    if (_has('mosquito')) {
      _put(
        c,
        'Fly',
        118 + 53 * math.cos(t * (_age('mosquito') < 1 ? 6 : 2)),
        99 + 24 * math.sin(t * 4),
        .68,
      );
    }
    if (_has('zs') && _age('zs') < 3) {
      _put(c, 'Doze', 111, 105 - t * 22 % 50, .76);
    }
    if (_has('wicket')) {
      final fall = _effects['wicket'] == 'fall';
      _put(c, 'Wicket', 278, fall ? 188 : 172, 1, fall ? 1.45 : 0);
      // The bowler owns the ball through frame 70. Continue from the
      // edge of his artboard until wicket.fall at 1360 ms.
      final delivery = _effects['kid'] == 'bowl' && _age('kid') < 1.36;
      if (!delivery || _age('kid') >= 70 / 60) {
        final v = delivery
            ? ((_age('kid') - 70 / 60) / (1.36 - 70 / 60)).clamp(0.0, 1.0)
            : _starts.containsKey('ball')
            ? (_age('ball') / .53).clamp(0.0, 1.0)
            : 0.0;
        final start = delivery ? const Offset(122, 173) : const Offset(84, 198);
        final position = Offset.lerp(start, const Offset(287, 211), v)!;
        _put(
          c,
          'Ball',
          position.dx - 4,
          position.dy - 4 - (delivery ? 8 : 43) * math.sin(math.pi * v),
          .5,
          t * 6,
        );
      }
    }
    if (_has('speaker')) _put(c, 'Mic', 279, 61, .9, -.43);
    if (_age('speaker') < 2) _burst(c, 280, 72, 18);
    if (_has('diya')) {
      _put(c, 'Tea', 114, 223, .84, 0, .48);
      if (_effects.containsKey('diya')) _put(c, 'Flame', 118, 205, .68);
    }
    for (final p in panel.characters) {
      final x = p.x * 400;
      switch (p.pose) {
        case 'standing_suitcase':
          _put(c, 'Case', x - 47, 170, .76);
        case 'batting':
          if (_effects['dev'] != 'swing' || _age('dev') > 2.1) {
            _put(c, 'Bat', x - 33, 168, .92, .24);
          }
        case 'floor_meal':
          _put(c, 'Meal', x - 36, 218);
        case 'standing_plate':
          _put(c, 'Meal', x - 9, 165, .76);
        case 'standing_tea' || 'standing_coffee':
          _put(c, 'Tea', x + 21, 168, .74);
        case 'standing_corn':
          _put(c, 'Corn', x - 34, 149, .83, -.22);
        case 'standing_sweets':
          _put(c, 'SweetBox', x - 49, 166, .8);
        case 'standing_cylinder':
          _put(c, 'Gas', x + 19, 169);
        case 'on_bed_biscuits':
          _put(c, 'SweetBox', x - 65, 158, .67);
        case 'sparkler':
          _put(c, 'Ray', x + 19, 172, .68, .49, 1.6);
          if (_effects.containsKey('sparkler')) {
            _burst(c, x + 31, 173, 16 + math.sin(t * 11) * 4);
          }
      }
    }
    if (ward || fair || hall) {
      if (ward && (scene.id == 's1e10' || _has('mic')))
        _put(c, 'Mic', scene.id == 's1e10' ? 289 : 240, 121);
      if (_age('mic') < 1) _burst(c, scene.id == 's1e10' ? 302 : 252, 134, 20);
      for (var i = 0; i < 4; i++) {
        _put(
          c,
          'Crowd',
          i * 116.0,
          221 + math.sin(t * (_age('crowd') < 2 ? 9 : 2) + i) * 5,
          .82,
        );
      }
      if (_age('flash') < .55) _burst(c, 242, 100, 40);
    }
    if (wet ||
        (lake && _has('rain')) ||
        _effects['rain'] == 'start' && (_has('rain') || _age('rain') < 2)) {
      for (var i = 0; i < 41; i++) {
        _put(
          c,
          'Drop',
          (i * 53 + 30 - t * 42) % 400.0,
          (i * 97 + i * i * 21 + t * 255) % 280.0 - 18,
          .8,
          .22,
        );
      }
    }
    if (_set == 'flood' || _effects['flood'] == 'rise') {
      _put(
        c,
        'Water',
        -10 + 6 * math.sin(t * 2),
        246 - 39 * _age('flood').clamp(0.0, 1.0) + 3 * math.sin(t),
      );
    }
  }
}
