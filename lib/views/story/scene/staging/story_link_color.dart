import 'dart:ui';

import 'package:words625/domain/story.dart';
import 'package:words625/views/story/scene/engine/story_palette.dart';

/// The colour that ties a cue's words to its object: the target's link
/// colour. Known before the game loads, so the text can underline linked
/// words from the first frame.
Color? storyLinkColor(StoryPanel panel, StoryCue? cue) {
  if (cue == null) return null;
  for (final character in panel.characters) {
    if (character.id == cue.target) {
      return switch (character.rig) {
        'char.dev' => StoryInk.teal,
        'char.raju' => StoryInk.brick,
        'char.landlady' => StoryInk.marigold,
        'char.cow' => StoryInk.brick,
        'char.chaiwala' => StoryInk.leaf,
        'char.priya' => StoryInk.marigoldShade,
        'char.boss' => StoryInk.ink,
        'char.kid' => StoryInk.brick,
        'char.son' => StoryInk.brick,
        'char.neta' => StoryInk.marigold,
        'char.amma' => StoryInk.brickShade,
        'char.daughter' => StoryInk.leafShade,
        _ => StoryInk.ink,
      };
    }
  }
  for (final prop in panel.props) {
    if (prop.id == cue.target) {
      return switch (prop.asset) {
        'prop.traffic_signal' => StoryInk.leaf,
        'prop.ceiling_fan' => StoryInk.teal,
        'prop.screen' ||
        'prop.stove_flame' ||
        'prop.stove_out' => StoryInk.teal,
        'prop.mic' || 'prop.crowd' || 'prop.pothole' => StoryInk.ink,
        'prop.ball' || 'prop.alarm_clock' => StoryInk.brick,
        'prop.rain' ||
        'prop.rain_coming' ||
        'prop.flood_rising' => StoryInk.teal,
        _ => StoryInk.marigold,
      };
    }
  }
  return null;
}
