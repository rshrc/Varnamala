part of 'story_rive_cast.dart';

/// Who looks at whom. The one speaking faces the person they are answering,
/// and everybody else faces the one speaking, so someone standing between two
/// people turns from one to the other.
extension _Turns on StoryRiveCast {
  /// Poses that can turn. The others hold a prop drawn on one side of them.
  static const _free = {
    'standing',
    'standing_suitcase',
    'standing_jar',
    'standing_bag',
    'standing_phone',
    'arms_crossed',
    'behind_counter',
  };

  /// Lines meant for somebody other than the last person to speak.
  static const _meantFor = {
    's1e10.b15': 'neta',
    's1e10.b16': 'neta',
    's1e10.b18': 'dev',
    's2e01.b07': 'dev',
    's2e05.b18': 'amma',
  };

  /// Before the first line everyone looks into the scene, except the one who
  /// speaks first: they are already turned to whoever they are about to greet.
  void _faceOpening() {
    if (panel.characters.any((p) => p.pose == 'on_stage')) return;
    final first = scene
        .beatsIn(panel.id)
        .where((b) => actors.containsKey(b.speaker))
        .firstOrNull;
    if (first == null) return;
    if (!_turn(first.speaker, _listener(first))) return;
    // Turned from the start, not turning.
    _starts.remove('turn.${first.speaker}');
    actors[first.speaker]!.stage.settle();
  }

  void _faceEachOther(StoryBeat beat) {
    if (!actors.containsKey(beat.speaker)) return;
    _turn(beat.speaker, _listener(beat));
    for (final id in actors.keys) {
      if (id != beat.speaker) _turn(id, beat.speaker);
    }
  }

  /// Who [beat] is said to: the last other person to speak, or the next one
  /// when nobody has yet.
  String? _listener(StoryBeat beat) {
    final meant = _dev ? _meantFor['${scene.id}.${beat.id}'] : null;
    if (meant != null) return meant;
    final beats = scene.beatsIn(panel.id).toList();
    final at = beats.indexWhere((b) => b.id == beat.id);
    bool other(StoryBeat b) =>
        b.speaker != beat.speaker && actors.containsKey(b.speaker);
    return (beats.take(at).where(other).lastOrNull ??
            beats.skip(at + 1).where(other).firstOrNull)
        ?.speaker;
  }

  /// Turns [id] to [toward]; false when they already look that way.
  bool _turn(String id, String? toward) {
    final pose = panel.characters.where((p) => p.id == id).firstOrNull?.pose;
    final actor = actors[id], other = actors[toward];
    if (actor == null || other == null || !_free.contains(pose)) return false;
    final facing = other.position.dx > actor.position.dx ? 'right' : 'left';
    if (actor.stage.model.enumerator('facing')?.value == facing) {
      return false;
    }
    actor.stage.set('facing', facing);
    if (!reducedMotion) _starts['turn.$id'] = _time;
    return true;
  }

  /// A quick swing round, so a turn is seen and not just a flipped picture.
  void _swing(Canvas c, StoryRiveActor a) {
    final age = _age('turn.${a.actorId}') / .18;
    if (age >= 1) return;
    c.translate(a.position.dx, 0);
    c.scale(.45 + .55 * Curves.easeOut.transform(age), 1);
    c.translate(-a.position.dx, 0);
  }
}
