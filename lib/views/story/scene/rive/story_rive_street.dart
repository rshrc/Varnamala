part of 'story_rive_cast.dart';

/// The street going by during a [StoryRide].
extension _Street on StoryRiveCast {
  StoryRide? _rideFor(StoryPanel panel) {
    final riding = panel.characters.any((p) => p.pose == 'in_auto_back');
    if (!riding || !(_set == 'street_auto' || wet)) return null;
    // The same drawings as the still street, taken apart so each layer can
    // move at its own speed.
    _boards['Sky'] = _without('Skyline', const [
      'Hedge',
      'Windows',
      'Apartments',
      'Distant',
    ]);
    _boards['City'] = _without('Skyline', const ['Sky', 'Sun']);
    _boards['Tarmac'] = _without('Road', const ['Paint']);
    _boards['Dashes'] = _without('Road', const ['Curb', 'Asphalt']);
    _driver
      ..lookBack(false)
      ..stage.settle();
    return StoryRide(
      pace: wet ? .45 : 1,
      // Amma sees her son next to a politician.
      stopsAt: _dev && scene.id == 's2e01' ? 'b18' : null,
    );
  }

  /// [name]'s artboard with some of its shapes moved out of the picture.
  rive.Artboard _without(String name, List<String> shapes) {
    final board = _file.artboard(name)!;
    board.advance(0);
    for (final shape in shapes) {
      // Setting only `x` does not redraw a shape that nothing animates.
      board.component(shape)!.worldTransform = rive.Mat2D.fromTranslate(
        5000,
        0,
      );
    }
    return board;
  }

  StoryRiveDriver get _driver =>
      actors.values.whereType<StoryRiveDriver>().first;

  void _rideTo(StoryBeat beat) {
    final ride = this.ride!;
    final beats = scene.beatsIn(panel.id).map((b) => b.id).toList();
    if (ride.stopsAt case final stop?) {
      ride.pullUp(stopping: beats.indexOf(beat.id) >= beats.indexOf(stop));
    }
    // Eyes on the road, with a look back while he talks.
    _driver.lookBack(beat.speaker == _driver.actorId);
  }

  void _streetBack(Canvas c) {
    final ride = this.ride!;
    _put(c, 'Sky', 0, 0);
    // Every other city block is mirrored, so the edges always meet. They
    // overlap by one unit to leave no gap.
    const block = 399.0;
    for (
      var i = (-ride.city / block).floor() - 1;
      ride.city + i * block < 400;
      i++
    ) {
      c.save();
      c.translate(ride.city + i * block, 0);
      if (i.isOdd) {
        c.translate(400, 0);
        c.scale(-1, 1);
      }
      c.clipRect(const Rect.fromLTWH(0, 0, 400, 260), doAntiAlias: false);
      _put(c, 'City', 0, 0);
      c.restore();
    }
    _put(c, 'Cloud', ((t * 9 + 112) % 500) - 92, 21);
    _put(c, 'Tarmac', 0, 160);
    // One dash of the road's paint, repeated.
    const gap = 123.0, first = 96.5;
    for (var x = ride.road % gap + first - 2 * gap; x < 400; x += gap) {
      c.save();
      c.clipRect(Rect.fromLTWH(x, 160, gap, 100));
      _put(c, 'Dashes', x - first, 160);
      c.restore();
    }
  }

  /// The pothole comes out from under the front wheel as it hits, and goes
  /// off behind the auto.
  void _potholeGoesBy(Canvas c) {
    if (reducedMotion) {
      _put(c, 'Pool', 139, 244, .7);
    } else if (_age('pothole') < 5) {
      _put(c, 'Pool', 154 + StoryRide.cruise * _age('pothole'), 244, .7);
    }
  }

  /// The second, smaller bump, when the back wheel reaches the pothole.
  double get _rearWheel {
    final age = _age('pothole') - 1.2;
    return age < 0 || age > .4 ? 0 : -6 * math.sin(age / .4 * math.pi);
  }

  /// The gas cylinder rides on the roof, like a VIP.
  void _roofRack(Canvas c) {
    c.save();
    _offset(c, _driver.stage);
    final hop = _age('pothole') < .5
        ? 9 * math.sin(_age('pothole') * 2 * math.pi)
        : 0.0;
    _put(c, 'Gas', 243, 70 - hop, .82);
    c.restore();
  }
}
