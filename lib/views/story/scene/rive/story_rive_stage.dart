import 'dart:ui';

import 'package:rive/rive.dart'
    show File, Renderer, Artboard, StateMachine, ViewModelInstance;
import 'package:words625/core/logger.dart';
import 'package:words625/views/story/scene/engine/story_palette.dart';

/// One artboard of the Rive cast, standing in a panel, with the View Model
/// that drives it.
///
/// [origin] is the artboard point (feet, a wheel) that stands at [at]. A
/// [mirrored] stage is turned round about that point.
class StoryRiveStage {
  StoryRiveStage._({
    required this.artboard,
    required this.stateMachine,
    required this.model,
    required this.at,
    required this.origin,
    required this.zoom,
    required this.mirrored,
    required this.width,
  });
  final Artboard artboard;
  final StateMachine stateMachine;
  final Offset at, origin;
  final double zoom, width;
  final bool mirrored;
  void draw(Canvas canvas) {
    canvas.save();
    canvas.translate(at.dx, at.dy);
    canvas.scale((mirrored ? -1 : 1) * zoom * width, zoom);
    canvas.translate(-origin.dx, -origin.dy);
    drawBoard(canvas, artboard);
    canvas.restore();
  }

  void dispose() {
    stateMachine.dispose();
    model.dispose();
    artboard.dispose();
  }

  /// Puts [artboardName] on stage with [look] already set, so its first frame
  /// is right. Null when the file does not have it.
  static StoryRiveStage? open(
    File file,
    String artboardName, {
    required Offset at,
    required Offset origin,
    required double zoom,
    bool mirrored = false,
    Map<String, Object> look = const {},
    double width = 1,
  }) {
    final artboard = file.artboard(artboardName);
    final machine = artboard?.defaultStateMachine();
    final model = artboard == null
        ? null
        : file.defaultArtboardViewModel(artboard)?.createDefaultInstance();
    if (artboard == null || machine == null || model == null) {
      logger.w('Story: the Rive cast has no artboard "$artboardName"');
      return null;
    }
    machine.bindViewModelInstance(model);
    final stage = StoryRiveStage._(
      artboard: artboard,
      stateMachine: machine,
      model: model,
      at: at,
      origin: origin,
      zoom: zoom,
      mirrored: mirrored,
      width: width,
    );
    look.forEach(stage.set);
    // Past the short blends into the chosen look.
    for (var i = 0; i < 24; i++) {
      machine.advanceAndApply(1 / 60);
    }
    return stage;
  }

  final ViewModelInstance model;

  /// Sets a View Model property: an enum by key, a switch or a number.
  void set(String property, Object value) {
    switch (value) {
      case final String key:
        model.enumerator(property)?.value = key;
      case final bool on:
        model.boolean(property)?.value = on;
      case final num number:
        model.number(property)?.value = number.toDouble();
    }
  }

  /// Lets a change made just now take hold before the next one.
  void settle() => stateMachine.advanceAndApply(1 / 60);

  /// Someone standing on their own feet in the `Hero` artboard.
  static StoryRiveStage? person(
    File file, {
    required String character,
    required double x,
    required double ground,
    required bool facingRight,
    Map<String, Object> look = const {},
  }) => open(
    file,
    'Hero',
    at: Offset(x, ground),
    origin: Offset(300, 772),
    zoom: switch (character) {
      'kid' => 0.132,
      'amma' => 0.182,
      'daughter' => 0.185,
      'boss' => 0.179,
      'son' => 0.215,
      'priya' => 0.199,
      'neta' => 0.193,
      // Riya in Chennai.
      'kavin' => 0.135,
      'lakshmi' || 'muniamma' => 0.184,
      'karthik' => 0.195,
      'arun' => 0.2,
      // Meera in Kochi.
      'kalyani' => 0.184,
      'naseema' => 0.188,
      'meera' || 'anu' => 0.195,
      // Sourav in Bhubaneswar.
      'bapi' => 0.135,
      'sarojini' => 0.184,
      'lipsa' => 0.195,
      // Simran in Hyderabad.
      'biji' => 0.182,
      'padma' => 0.186,
      'simran' || 'shyamala' || 'sravya' => 0.195,
      'chaitu' || 'ravi' => 0.2,
      // Kabir in Guwahati. Juri is twelve: taller than the little ones.
      'juri' => 0.156,
      'bina' => 0.188,
      'deuta' => 0.192,
      'kabir' || 'montu' => 0.2,
      // Maya in Kathmandu.
      'hajuraama' => 0.18,
      'maya' || 'bibek' || 'pema' => 0.195,
      'microdai' => 0.198,
      // One Word a Day.
      'nusrat' => 0.186,
      'rustom' => 0.19,
      'ameer' => 0.196,
      'nikhil' => 0.2,
      // Arjun en la Ciudad de México. Sofi is nine.
      'sofi' => 0.156,
      'lupe' => 0.184,
      'chayo' => 0.19,
      'arjun' || 'memo' => 0.2,
      // Anu in Hamburg.
      'albers' => 0.19,
      'petersen' => 0.192,
      'anumathew' => 0.195,
      'emre' => 0.198,
      'jonas' => 0.2,
      // Rohan a Napoli.
      'titina' => 0.18,
      'gennaro' => 0.19,
      'chiara' => 0.195,
      'salvatore' => 0.196,
      'rohan' => 0.2,
      _ => 0.19,
    },
    width: switch (character) {
      'boss' => 1.21,
      'kid' => 1.12,
      'chaiwala' || 'neta' => 1.10,
      'son' => 0.93,
      'kavin' || 'bapi' || 'hari' => 1.1,
      'lakshmi' => 0.96,
      'muniamma' || 'manager' || 'basheer' => 1.06,
      'kalyani' => 0.98,
      'rao' => 1.06,
      'juri' => 1.06,
      'rustom' || 'montu' => 1.06,
      'sofi' || 'emre' || 'gennaro' => 1.06,
      _ => 1,
    },
    look: {
      'character': character,
      'facing': facingRight ? 'right' : 'left',
      ...look,
    },
  );

  /// The auto-rickshaw with its people, its middle at [x]. The artboard drives
  /// to the right; the stories' auto comes in from the right, so it is
  /// mirrored.
  static StoryRiveStage? auto(
    File file, {
    required double x,
    String driver = 'raju',
    required String? passenger,
    required bool driverTurned,
  }) => open(
    file,
    'Auto',
    at: Offset(x, storyWorldHeight - 5),
    origin: Offset(505, 744),
    zoom: 0.205,
    mirrored: true,
    look: {
      // Raju is the artboard's own driver.
      if (driver != 'raju') 'driver': driver,
      'hasPassenger': passenger != null,
      if (passenger != null) 'passenger': passenger,
      'driverFacing': driverTurned ? 'left' : 'right',
      'driverAction': driverTurned ? 'idle' : 'drive',
    },
  );
}

void drawBoard(Canvas canvas, Artboard board) {
  final renderer = Renderer.make(canvas);
  try {
    board.draw(renderer);
  } finally {
    renderer.dispose();
  }
}
