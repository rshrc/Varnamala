// Dart imports:
import 'dart:math';

// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import 'package:words625/core/identity.dart';

/// A small rangoli: petals around a centre, derived entirely from a seed
/// string.
///
/// Drawn rather than fetched, so a learner's avatar never involves a request to
/// Google's photo CDN — which would leak both their account and their IP to a
/// third party every time someone opened the leaderboard.
class Identicon extends StatelessWidget {
  const Identicon({super.key, required this.seed, this.size = 44});

  /// Anything stable and per-user — the handle, or the user id.
  final String seed;
  final double size;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.square(size),
    painter: _RangoliPainter(identiconSeed(seed)),
  );
}

class _RangoliPainter extends CustomPainter {
  _RangoliPainter(this.seed);

  final int seed;

  /// Ground, outer petals, inner petals, centre. Mixed by hand rather than
  /// from a random hue, so nobody is dealt an ugly one.
  static const _powders = [
    [
      Color(0xFF14A89B),
      Color(0xFFD2F7F0),
      Color(0xFFFF8A65),
      Color(0xFFFFE08A),
    ],
    [
      Color(0xFF4A7BEA),
      Color(0xFFDCE8FF),
      Color(0xFFFFC44D),
      Color(0xFFFF6B81),
    ],
    [
      Color(0xFFE9607E),
      Color(0xFFFFE3E9),
      Color(0xFF7D55D8),
      Color(0xFFFFD670),
    ],
    [
      Color(0xFF8468E6),
      Color(0xFFEAE3FF),
      Color(0xFF3CCFB0),
      Color(0xFFFFE08A),
    ],
    [
      Color(0xFFF28C38),
      Color(0xFFFFEBD3),
      Color(0xFFDB4A6E),
      Color(0xFFFFF0AE),
    ],
    [
      Color(0xFF3A9E6E),
      Color(0xFFDBF4E5),
      Color(0xFFFFC44D),
      Color(0xFFE9607E),
    ],
    [
      Color(0xFF2C96C9),
      Color(0xFFD8F1FC),
      Color(0xFFFF8FA3),
      Color(0xFFFFE08A),
    ],
    [
      Color(0xFFB4559A),
      Color(0xFFFAE2F2),
      Color(0xFFFFC44D),
      Color(0xFF6E8FF0),
    ],
  ];

  int _pick(int shift, int count) => (seed >> shift) % count;

  @override
  void paint(Canvas canvas, Size size) {
    final r = size.width / 2;
    final [ground, outer, inner, centre] = _powders[_pick(0, _powders.length)];
    final petals = const [5, 6, 8][_pick(4, 3)];
    canvas
      ..translate(r, r)
      ..drawCircle(Offset.zero, r, Paint()..color = ground);

    final slot = 2 * pi / petals;
    _ring(
      canvas,
      petals,
      0,
      _petal(_pick(8, 3), r * .84, r * slot * .40),
      outer,
    );
    _ring(
      canvas,
      petals,
      slot / 2,
      _petal(_pick(12, 3), r * .55, r * slot * .24),
      inner,
    );
    if (_pick(16, 2) == 0) {
      final dot = Path()
        ..addOval(
          Rect.fromCircle(center: Offset(0, -r * .76), radius: r * .07),
        );
      _ring(canvas, petals, slot / 2, dot, centre);
    }
    canvas.drawCircle(Offset.zero, r * .19, Paint()..color = centre);
  }

  /// One petal pointing up: round, pointed, or wide at the tip.
  Path _petal(int kind, double length, double width) => switch (kind) {
    0 => Path()..addOval(Rect.fromLTRB(-width / 2, -length, width / 2, 0)),
    1 =>
      Path()
        ..quadraticBezierTo(-width, -length * .55, 0, -length)
        ..quadraticBezierTo(width, -length * .55, 0, 0),
    _ =>
      Path()
        ..lineTo(-width / 2, -length + width / 2)
        ..arcToPoint(
          Offset(width / 2, -length + width / 2),
          radius: Radius.circular(width / 2),
        )
        ..close(),
  };

  void _ring(Canvas canvas, int count, double turn, Path petal, Color color) {
    canvas.save();
    canvas.rotate(turn);
    for (var i = 0; i < count; i++) {
      canvas.drawPath(petal, Paint()..color = color);
      canvas.rotate(2 * pi / count);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_RangoliPainter old) => old.seed != seed;
}
