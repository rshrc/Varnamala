import 'package:flame/components.dart';
import 'package:words625/views/story/scene/effects/night_tint.dart';
import 'package:words625/views/story/scene/effects/weather.dart';
import 'package:words625/views/story/scene/props/kochi_blue_door.dart';
import 'package:words625/views/story/scene/sets/aunty_house.dart';
import 'package:words625/views/story/scene/sets/chai_stall.dart';
import 'package:words625/views/story/scene/sets/cinema.dart';
import 'package:words625/views/story/scene/sets/chennai_central.dart';
import 'package:words625/views/story/scene/sets/chennai_library.dart';
import 'package:words625/views/story/scene/sets/cricket_lane.dart';
import 'package:words625/views/story/scene/sets/home_dining.dart';
import 'package:words625/views/story/scene/sets/kitchen.dart';
import 'package:words625/views/story/scene/sets/kochi_jetty.dart';
import 'package:words625/views/story/scene/sets/kochi_lane.dart';
import 'package:words625/views/story/scene/sets/kochi_printshop.dart';
import 'package:words625/views/story/scene/sets/meeting_room.dart';
import 'package:words625/views/story/scene/sets/office.dart';
import 'package:words625/views/story/scene/sets/pg_door.dart';
import 'package:words625/views/story/scene/sets/pg_room.dart';
import 'package:words625/views/story/scene/sets/signal.dart';
import 'package:words625/views/story/scene/sets/street.dart';
import 'package:words625/views/story/scene/sets/terrace.dart';
import 'package:words625/views/story/scene/sets/veg_corner.dart';

/// Only panels with a drawn backdrop are played by the reader.
const Set<String> storyDrawnBackdrops = {
  'bg.bus_stand',
  'bg.street_auto',
  'bg.signal',
  'bg.pg_door',
  'bg.pg_door_night',
  'bg.pg_room',
  'bg.pg_room_night',
  'bg.home_dining',
  'bg.chai_stall',
  'bg.office',
  'bg.cricket_lane',
  'bg.flood',
  'bg.pg_door_rain',
  'bg.terrace',
  'bg.terrace_night',
  'bg.terrace_festival',
  'bg.kitchen',
  'bg.meeting_room',
  'bg.pg_door_festival',
  'bg.ward_meeting',
  'bg.lake_dawn',
  'bg.lake_night',
  'bg.fair',
  'bg.hall',
  'bg.chennai_central',
  'bg.aunty_house',
  'bg.aunty_house_home',
  'bg.aunty_house_dawn',
  'bg.aunty_house_night',
  'bg.aunty_house_rain',
  'bg.aunty_house_pongal',
  'bg.veg_corner',
  'bg.cinema',
  'bg.chennai_library',
  'bg.chennai_library_closed',
  'bg.chennai_library_wet',
  'bg.kochi_jetty',
  'bg.vypin_jetty',
  'bg.kochi_lane',
  'bg.kochi_blue_door',
  'bg.kochi_blue_door_open',
  'bg.kochi_blue_door_moving',
  'bg.kochi_printshop',
  'bg.kochi_jetty_empty',
  'bg.kochi_new_jetty',
  'bg.kochi_lane_rain',
};

/// Actors a backdrop brings with it, which a cue can name like a prop: the
/// crane over the terrace, the lights on the house at Deepavali.
const Map<String, Set<String>> storyBackdropActors = {
  'bg.bus_stand': {'fg.crowd'},
  'bg.terrace': {'crane'},
  'bg.chennai_central': {'crowd'},
  'bg.cinema': {'crowd'},
  'bg.aunty_house_rain': {'rain'},
  'bg.terrace_night': {'crane'},
  'bg.terrace_festival': {'crane'},
  'bg.pg_door_festival': {'lights'},
  'bg.flood': {'flood', 'rain'},
  'bg.pg_door_rain': {'rain'},
  'bg.lake_dawn': {'foam'},
  'bg.lake_night': {'foam'},
  'bg.kochi_blue_door_moving': {'door'},
};

/// A backdrop and the small lives going on in it.
List<Component> storyBackground(String id) => switch (id) {
  'bg.chennai_library' => [ChennaiLibraryBackdrop()],
  'bg.chennai_library_closed' => [ChennaiLibraryBackdrop(closed: true)],
  'bg.chennai_library_wet' => [ChennaiLibraryBackdrop(wet: true)],
  'bg.kochi_jetty' => [KochiJettyBackdrop()],
  'bg.kochi_jetty_empty' => [KochiJettyBackdrop(showFerry: false)],
  'bg.kochi_new_jetty' => [KochiJettyBackdrop(newLanding: true)],
  'bg.vypin_jetty' => [KochiJettyBackdrop(vypin: true)],
  'bg.kochi_lane' => [KochiLaneBackdrop()],
  'bg.kochi_lane_rain' => [KochiLaneBackdrop(), RainOverlay(actorId: 'rain')],
  'bg.kochi_blue_door' => [KochiLaneBackdrop(atHouse: true)],
  'bg.kochi_blue_door_open' => [
    KochiLaneBackdrop(atHouse: true, openDoor: true),
  ],
  'bg.kochi_blue_door_moving' => [
    KochiLaneBackdrop(atHouse: true, movingDoor: true),
    KochiBlueDoor(),
  ],
  'bg.kochi_printshop' => [KochiPrintshopBackdrop()],
  'bg.signal' => [SignalBackdrop(), BanyanMonkey()],
  // Riya in Chennai: Lakshmi aunty's house, through the day and the year.
  'bg.aunty_house' => [AuntyHouseBackdrop(), WallCrow()],
  'bg.aunty_house_home' => [AuntyHouseBackdrop(toLet: false), WallCrow()],
  'bg.aunty_house_dawn' => [
    AuntyHouseBackdrop(time: AuntyHouseTime.dawn, toLet: false),
    WallCrow(),
  ],
  'bg.aunty_house_night' => [
    AuntyHouseBackdrop(time: AuntyHouseTime.night, toLet: false),
    NightTint(),
  ],
  'bg.aunty_house_rain' => [
    AuntyHouseBackdrop(time: AuntyHouseTime.night, toLet: false),
    NightTint(),
    RainOverlay(actorId: 'rain'),
  ],
  'bg.aunty_house_pongal' => [
    AuntyHouseBackdrop(time: AuntyHouseTime.pongal, toLet: false),
    WallCrow(),
  ],
  'bg.veg_corner' => [VegCornerBackdrop(), VegHeaps(), CornerDog()],
  'bg.cinema' => [
    CinemaBackdrop(),
    CinemaSeatsFront(),
    CinemaCrowd(actorId: 'crowd'),
  ],
  'bg.chennai_central' => [
    ChennaiCentralBackdrop(),
    StationCrowd(actorId: 'crowd'),
    CornicePigeons(),
    HeatShimmer(),
  ],
  'bg.pg_door' => [PgDoorBackdrop(), WallSquirrel()],
  'bg.pg_room' => [PgRoomBackdrop()],
  'bg.pg_room_night' => [PgRoomBackdrop(), NightWindow(), NightTint()],
  'bg.home_dining' => [HomeDiningBackdrop(), HoardingLight()],
  'bg.chai_stall' => [ChaiStallBackdrop(), KettleSteam(at: Vector2(168, 136))],
  'bg.office' => [OfficeBackdrop()],
  'bg.terrace' => [TerraceBackdrop(), Crane(actorId: 'crane')],
  'bg.terrace_night' => [
    TerraceBackdrop(night: true),
    Crane(actorId: 'crane', night: true),
  ],
  // Deepavali night on the roof: a lamp on every few feet of parapet.
  'bg.terrace_festival' => [
    TerraceBackdrop(night: true),
    Crane(actorId: 'crane', night: true),
    TerraceLamps(),
  ],
  'bg.kitchen' => [KitchenBackdrop()],
  'bg.meeting_room' => [MeetingRoomBackdrop()],
  'bg.cricket_lane' => [
    CricketLaneBackdrop(),
    ChalkPitch(),
    StreetDog(at: Vector2(28, 232)),
  ],
  _ => [
    StreetBackdrop(),
    StreetDog(),
    PosterCrow(),
    PosterFlap(),
    RoofCat(),
    KettleSteam(),
  ],
};
