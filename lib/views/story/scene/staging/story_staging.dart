import 'package:flame/components.dart';
import 'package:words625/core/logger.dart';
import 'package:words625/domain/story.dart';
import 'package:words625/views/story/scene/engine/story_actor.dart';
import 'package:words625/views/story/scene/engine/story_palette.dart';
import 'package:words625/views/story/scene/sets/aunty_house.dart';
import 'package:words625/views/story/scene/sets/chennai_library.dart';
import 'package:words625/views/story/scene/sets/kochi_jetty.dart';
import 'package:words625/views/story/scene/sets/kochi_lane.dart';
import 'package:words625/views/story/scene/sets/kochi_printshop.dart';
import 'package:words625/views/story/scene/staging/poses/amma_poses.dart';
import 'package:words625/views/story/scene/staging/poses/chaiwala_poses.dart';
import 'package:words625/views/story/scene/staging/poses/cow_poses.dart';
import 'package:words625/views/story/scene/staging/poses/daughter_poses.dart';
import 'package:words625/views/story/scene/staging/poses/karthik_poses.dart';
import 'package:words625/views/story/scene/staging/poses/kavin_poses.dart';
import 'package:words625/views/story/scene/staging/poses/lakshmi_poses.dart';
import 'package:words625/views/story/scene/staging/poses/manager_poses.dart';
import 'package:words625/views/story/scene/staging/poses/muniamma_poses.dart';
import 'package:words625/views/story/scene/staging/poses/priya_poses.dart';
import 'package:words625/views/story/scene/staging/poses/riya_poses.dart';
import 'package:words625/views/story/scene/staging/poses/selvam_poses.dart';
import 'package:words625/views/story/scene/staging/poses/son_poses.dart';

/// Turns a panel's cast and props into what is drawn: who stands where, in
/// which pose, and the things around them. Each character's poses are in
/// staging/poses/, the props in story_props.dart.
class StoryStaging {
  StoryStaging({
    required this.panel,
    required this.register,
    required this.actors,
  });

  final StoryPanel panel;

  /// Records an actor, so cues can find it by id.
  final T Function<T extends StoryActor>(T actor) register;

  /// Every actor registered so far, by id.
  final Map<String, StoryActor> actors;

  /// [placement] drawn: the character in their pose, with anything the
  /// pose brings along (the auto Raju sits in, the bed Dev lies in).
  List<Component> place(StoryPlacement placement) => switch (placement.rig) {
    'char.cow' => placeCow(placement),
    // Riya in Chennai.
    'char.riya' => placeRiya(placement),
    'char.selvam' => placeSelvam(placement),
    'char.manager' => placeManager(placement),
    'char.kavin' => placeKavin(placement),
    'char.lakshmi' => placeLakshmi(placement),
    'char.karthik' => placeKarthik(placement),
    'char.muniamma' => placeMuniamma(placement),
    'char.broker' => placeBroker(placement),
    'char.arun' => placeSon(placement),
    // Meera in Kochi.
    'char.meera' => placePriya(placement),
    'char.basheer' => placeChaiwala(placement),
    'char.naseema' => placeLakshmi(placement),
    'char.anu' => placeDaughter(placement),
    'char.kalyani' => placeAmma(placement),
    _ => unplaced(placement),
  };

  /// A pose with no art yet: nothing is drawn, and the gap is logged.
  List<Component> unplaced(StoryPlacement placement) {
    logger.w('Story: no art yet for ${placement.rig} / ${placement.pose}');
    return [];
  }

  /// Where feet meet the floor in this panel's backdrop.
  double get ground => switch (panel.background) {
    'bg.chai_stall' => 250,
    'bg.pg_room' || 'bg.pg_room_night' => 222,
    'bg.home_dining' => 228,
    'bg.office' => 226,
    'bg.kitchen' || 'bg.meeting_room' => 226,
    'bg.terrace' || 'bg.terrace_night' || 'bg.terrace_festival' => 230,
    'bg.chennai_library' ||
    'bg.chennai_library_closed' ||
    'bg.chennai_library_wet' => ChennaiLibraryBackdrop.ground,
    'bg.kochi_jetty' ||
    'bg.kochi_jetty_empty' ||
    'bg.kochi_new_jetty' ||
    'bg.vypin_jetty' => KochiJettyBackdrop.ground,
    'bg.kochi_lane' ||
    'bg.kochi_lane_rain' ||
    'bg.kochi_blue_door' ||
    'bg.kochi_blue_door_moving' ||
    'bg.kochi_blue_door_open' => KochiLaneBackdrop.ground,
    'bg.kochi_printshop' => KochiPrintshopBackdrop.ground,
    final bg when bg.startsWith('bg.aunty_house') => AuntyHouseBackdrop.ground,
    _ => 216,
  };

  /// Characters face the middle of the picture, toward whoever they are
  /// talking to.
  double facing(StoryPlacement placement) => placement.x < 0.5 ? 1 : -1;

  /// Where [id] stands, across the picture.
  double xOf(String id) =>
      (panel.characters.where((c) => c.id == id).firstOrNull?.x ?? 0.5) *
      storyWorldWidth;
}
