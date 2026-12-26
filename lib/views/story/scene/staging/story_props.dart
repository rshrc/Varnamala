import 'dart:ui';

import 'package:flame/components.dart';
import 'package:words625/core/logger.dart';
import 'package:words625/domain/story.dart';
import 'package:words625/views/story/scene/effects/power_cut.dart';
import 'package:words625/views/story/scene/effects/weather.dart';
import 'package:words625/views/story/scene/engine/story_actor.dart';
import 'package:words625/views/story/scene/engine/story_palette.dart';
import 'package:words625/views/story/scene/props/alarm_clock.dart';
import 'package:words625/views/story/scene/props/auto_rickshaw.dart';
import 'package:words625/views/story/scene/props/festival.dart';
import 'package:words625/views/story/scene/props/kochi_bag.dart';
import 'package:words625/views/story/scene/props/kochi_paper.dart';
import 'package:words625/views/story/scene/sets/aunty_house.dart';
import 'package:words625/views/story/scene/sets/kitchen.dart';
import 'package:words625/views/story/scene/sets/meeting_room.dart';
import 'package:words625/views/story/scene/sets/pg_room.dart';
import 'package:words625/views/story/scene/sets/signal.dart';
import 'package:words625/views/story/scene/staging/story_staging.dart';

/// The props a panel names: things a cue can act on, and furniture that
/// just stands there.
extension StoryProps on StoryStaging {
  StoryActor? actorFor(StoryProp prop) {
    switch (prop.asset) {
      case 'prop.auto_meter':
        final driver = panel.characters
            .where((c) => '${c.id}.auto' == prop.attach)
            .firstOrNull;
        final dx = driver == null ? 0.0 : driver.x * storyWorldWidth - 260;
        return AutoMeter(actorId: prop.id, position: Vector2(212 + dx, 150));
      // The kolam at the gate: finished, blank (drawn on cue), or Riya's
      // first, crooked one.
      case 'prop.kolam':
        return Kolam(actorId: prop.id);
      case 'prop.kolam_blank':
        return Kolam(actorId: prop.id, drawn: false);
      case 'prop.kolam_crooked':
        return Kolam(actorId: prop.id, drawn: false, crooked: true);
      case 'prop.traffic_signal':
        return TrafficSignal(actorId: prop.id);
      case 'prop.ceiling_fan':
        return CeilingFan(actorId: prop.id);
      case 'prop.alarm_clock':
        return AlarmClock(actorId: prop.id);
      case 'prop.rain_coming':
        return RainOverlay(actorId: prop.id, falling: false);
      case 'prop.candle':
        return Candle(actorId: prop.id, at: Vector2(196, 238));
      case 'prop.power_cut':
        return PowerCut(actorId: prop.id);
      case 'prop.stove_flame':
        return StoveFlame(actorId: prop.id);
      case 'prop.diya':
        return Diya(actorId: prop.id, at: Vector2(200, 232));
      case 'prop.fireworks':
        return Fireworks(
          actorId: prop.id,
          sky: panel.background.startsWith('bg.terrace')
              ? const Rect.fromLTRB(20, 8, 380, 84)
              : const Rect.fromLTRB(10, 6, 170, 48),
        );
      default:
        logger.w('Story: no art yet for ${prop.asset}');
        return null;
    }
  }

  /// Furniture and scenery that a prop names but no cue acts on.
  Component? setPieceFor(StoryProp prop) => switch (prop.asset) {
    'prop.kochi_blue_bag' || 'prop.kochi_red_bag' => KochiBag(
      x: xOf(prop.attach ?? '') + 28,
      ground: ground,
      blue: prop.asset == 'prop.kochi_blue_bag',
    ),
    'prop.kochi_door_photo' || 'prop.kochi_letter' => KochiPaper(
      prop.asset.substring('prop.'.length),
      x: 200,
      y: 159,
    ),
    'prop.kochi_notice' ||
    'prop.kochi_route_map' ||
    'prop.kochi_wet_route_map' => KochiPaper(
      prop.asset.substring('prop.'.length),
      x: prop.attach == null ? 200 : xOf(prop.attach!) + 38,
      y: ground - 39,
    ),
    'prop.meeting_table' => MeetingTable(
      laptops: [for (final c in panel.characters) c.x * storyWorldWidth],
    ),
    _ => null,
  };
}
