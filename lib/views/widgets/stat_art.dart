import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// The things a learner earns, drawn like the scenery on the path.
///
/// Use these instead of a stock icon, so XP is the same bolt and gems are the
/// same gem on every screen.
enum StatArt {
  xp(Color(0xFFFFC42E)),
  streak(Color(0xFFFF8A1F)),
  gem(Color(0xFF35BFFF)),
  heart(Color(0xFFFF4F6D)),
  accuracy(Color(0xFF2CC877));

  const StatArt(this.color);

  /// The main colour of the drawing, for the card around it. Not for text.
  final Color color;

  Widget icon({double size = 34}) => SvgPicture.asset(
    'assets/images/stat_$name.svg',
    width: size,
    height: size,
    excludeFromSemantics: true,
  );
}
