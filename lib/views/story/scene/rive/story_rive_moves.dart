/// What a Rive character does for one of the stories' moves.
class StoryRiveMove {
  const StoryRiveMove(this.seconds, {this.action, this.emotion, this.bag});

  /// How long it plays before the character goes back to rest.
  final double seconds;

  /// The `HeroAction` to play, if the body moves.
  final String? action;

  /// The `HeroEmotion` to wear, if only the face changes.
  final String? emotion;

  /// Where the bag is from now on, for the moves that put it down or pick it
  /// up.
  final String? bag;
}

/// The stories' move names, as the Rive cast plays them. One-shot actions last
/// as long as their animation; looping ones (`nod`, `laugh`) are cut to a few
/// rounds.
const Map<String, StoryRiveMove> storyRiveMoves = {
  'look_over_glasses': StoryRiveMove(2.15, action: 'look_over_glasses'),
  'hold_up_ten': StoryRiveMove(2.15, action: 'hold_up_ten'),
  'look_around': StoryRiveMove(2.5, action: 'look_around'),
  'wave': StoryRiveMove(2.5, action: 'wave'),
  'yawn': StoryRiveMove(2.1, action: 'yawn'),
  'nod': StoryRiveMove(1, action: 'nod'),
  'hold_up_fingers': StoryRiveMove(2.15, action: 'hold_up_fingers'),
  'shrug': StoryRiveMove(1.65, action: 'shrug'),
  'eyes_wide': StoryRiveMove(1.4, action: 'shocked_jump'),
  'laugh': StoryRiveMove(1.6, action: 'laugh'),
  'sigh_nod': StoryRiveMove(2.15, action: 'sigh'),
  'sheepish': StoryRiveMove(2.15, action: 'sheepish'),
  'head_shake': StoryRiveMove(1.3, action: 'shake_head'),
  'bag_drop': StoryRiveMove(1.5, action: 'bag_drop', bag: 'ground'),
  'bag_heft': StoryRiveMove(1.8, action: 'bag_lift', bag: 'held'),
  'smug': StoryRiveMove(2, emotion: 'smug'),
  'smile': StoryRiveMove(2, emotion: 'happy'),
  'think': StoryRiveMove(2.1, action: 'think'),
  'facepalm': StoryRiveMove(2.1, action: 'facepalm'),
  'approach': StoryRiveMove(2.1, action: 'walk'),
  'pour': StoryRiveMove(2.1, action: 'pour'),
  'belly': StoryRiveMove(2.1, action: 'hungry'),
  'eat': StoryRiveMove(2.1, action: 'eat'),
  'slap': StoryRiveMove(2.1, action: 'slap'),
  'toss': StoryRiveMove(2.1, action: 'toss'),
  'spicy': StoryRiveMove(2.1, action: 'spicy'),
  'wake': StoryRiveMove(2.1, action: 'wake'),
  'bowl': StoryRiveMove(2.1, action: 'bowl'),
  'cheer': StoryRiveMove(2.1, action: 'cheer'),
  'swing': StoryRiveMove(2.1, action: 'bat_swing'),
  'serve': StoryRiveMove(2.1, action: 'serve'),
  'giggle': StoryRiveMove(2.1, action: 'giggle'),
  'point': StoryRiveMove(2.1, action: 'point'),
  'fume': StoryRiveMove(2.1, action: 'fume'),
  'type': StoryRiveMove(2.1, action: 'laptop_type'),
  'namaste': StoryRiveMove(2.1, action: 'namaste'),
};
