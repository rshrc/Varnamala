/// The names of the View Model properties that drive one person.
class StoryRiveControls {
  /// Someone with the `Hero` artboard to themselves.
  const StoryRiveControls.person()
    : action = 'action',
      emotion = 'emotion',
      talking = 'talking',
      mouth = 'mouth',
      bag = 'bag';

  /// The driver in the `Auto` artboard.
  const StoryRiveControls.driver({this.action = 'driverAction'})
    : emotion = 'driverEmotion',
      talking = 'driverTalking',
      mouth = 'driverMouth',
      bag = null;

  /// The passenger in the `Auto` artboard.
  const StoryRiveControls.passenger()
    : action = 'passengerAction',
      emotion = 'passengerEmotion',
      talking = 'passengerTalking',
      mouth = 'passengerMouth',
      bag = null;

  const StoryRiveControls.dev()
    : action = 'devAction',
      emotion = 'devEmotion',
      talking = 'devTalking',
      mouth = 'devMouth',
      bag = 'bag';

  const StoryRiveControls.landlady()
    : action = 'landladyAction',
      emotion = 'landladyEmotion',
      talking = 'landladyTalking',
      mouth = 'landladyMouth',
      bag = null;

  final String action;
  final String emotion;
  final String talking;
  final String mouth;

  /// Null for someone who has no bag to hold.
  final String? bag;
}
