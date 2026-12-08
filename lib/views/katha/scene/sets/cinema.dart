import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:words625/views/katha/scene/engine/katha_actor.dart';
import 'package:words625/views/katha/scene/engine/katha_palette.dart';

/// `bg.cinema`: a single-screen theatre at six in the morning on release
/// day. The screen blazing at the top, the beam from the projection booth,
/// rows of heads in the dark, garlands on the screen's edge. People sit in
/// the front row; [CinemaSeatsFront] hides them below the shoulders.
class CinemaBackdrop extends PositionComponent {
  CinemaBackdrop() : super(priority: -10);

  /// Where a seated person's feet go: their shoulders clear the seat backs.
  static const double seatedFeet = 268;

  late final Picture _picture = () {
    final recorder = PictureRecorder();
    _paint(Canvas(recorder));
    return recorder.endRecording();
  }();

  @override
  void render(Canvas canvas) => canvas.drawPicture(_picture);

  static void _paint(Canvas canvas) {
    final dark = Color.lerp(kathaNightSky, KathaInk.ink, 0.35)!;
    canvas.drawRect(
      const Rect.fromLTWH(0, 0, kathaWorldWidth, kathaWorldHeight),
      Paint()..color = dark,
    );
    // The screen, and the light coming off it.
    const screen = Rect.fromLTRB(70, 14, 330, 92);
    canvas.drawRect(
      screen.inflate(30),
      Paint()
        ..shader = Gradient.radial(screen.center, 180, [
          KathaInk.paper.withValues(alpha: 0.18),
          KathaInk.paper.withValues(alpha: 0),
        ]),
    );
    canvas.drawRect(
      screen,
      Paint()..color = Color.lerp(KathaInk.paper, KathaInk.marigold, 0.25)!,
    );
    // On it: the star's silhouette, mid-punch-line, larger than life.
    canvas.drawCircle(
      const Offset(200, 40),
      12,
      Paint()..color = KathaInk.ink.withValues(alpha: 0.55),
    );
    canvas.drawPath(
      Path()
        ..moveTo(178, 92)
        ..quadraticBezierTo(184, 54, 200, 52)
        ..quadraticBezierTo(216, 54, 222, 92)
        ..close(),
      Paint()..color = KathaInk.ink.withValues(alpha: 0.55),
    );
    canvas.drawLine(
      const Offset(214, 62),
      const Offset(246, 40),
      Paint()
        ..color = KathaInk.ink.withValues(alpha: 0.55)
        ..strokeWidth = 6
        ..strokeCap = StrokeCap.round,
    );
    // Marigold garlands looped along the screen's top edge: fans did that.
    for (var x = 74.0; x < 326; x += 26) {
      canvas.drawArc(
        Rect.fromLTWH(x, 6, 26, 16),
        0,
        math.pi,
        false,
        Paint()
          ..color = KathaInk.marigold
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3,
      );
    }
    // The projector beam from the back, over everyone's heads.
    canvas.drawPath(
      Path()
        ..moveTo(394, 30)
        ..lineTo(330, 16)
        ..lineTo(330, 92)
        ..close(),
      Paint()..color = KathaInk.paper.withValues(alpha: 0.08),
    );
    // Rows of heads, lit from the screen, darker toward the back.
    for (var row = 0; row < 4; row++) {
      final y = 140.0 + row * 20;
      final shade = Color.lerp(
        KathaInk.ink,
        KathaInk.skyline,
        0.18 + row * 0.06,
      )!;
      for (var x = 8.0 + (row.isOdd ? 10 : 0); x < 400; x += 22) {
        canvas.drawCircle(Offset(x, y), 7 + row * 0.6, Paint()..color = shade);
        canvas.drawRect(
          Rect.fromLTRB(x - 10, y + 5, x + 10, y + 20),
          Paint()..color = shade,
        );
      }
      canvas.drawRect(
        Rect.fromLTRB(0, y + 12, 400, y + 20),
        Paint()..color = Color.lerp(KathaInk.brickShade, dark, 0.55)!,
      );
    }
  }
}

/// The front row's seat backs, drawn over the people sitting in it: deep red
/// velvet gone bald at the edges, numbers stencilled on the back.
class CinemaSeatsFront extends PositionComponent {
  CinemaSeatsFront() : super(priority: 6);

  @override
  void render(Canvas canvas) {
    final velvet = Paint()
      ..color = Color.lerp(KathaInk.brick, KathaInk.ink, 0.3)!;
    final worn = Paint()
      ..color = Color.lerp(KathaInk.brick, KathaInk.paper, 0.2)!;
    for (var x = 0.0; x < 400; x += 40) {
      final seat = RRect.fromLTRBR(
        x + 2,
        214,
        x + 38,
        262,
        const Radius.circular(6),
      );
      canvas.drawRRect(seat, velvet);
      canvas.drawRRect(
        RRect.fromLTRBR(x + 4, 214, x + 36, 219, const Radius.circular(4)),
        worn,
      );
      canvas.drawRect(
        Rect.fromLTRB(x + 16, 236, x + 24, 242),
        Paint()..color = KathaInk.paper.withValues(alpha: 0.4),
      );
    }
  }
}

/// The house, all at once: when cued (`crowd cheer`), arms go up, whistles,
/// and a storm of torn-paper confetti falls through the screen's light.
class CinemaCrowd extends KathaActor {
  CinemaCrowd({required super.actorId})
    : super(
        linkColor: KathaInk.marigold,
        position: Vector2.zero(),
        priority: -6,
      );

  double _left = 0;
  double _clock = 0;

  @override
  Offset get glowCentre => const Offset(200, 160);
  @override
  double get glowRadius => 120;
  @override
  Vector2 get bubbleAnchor => Vector2(200, 130);

  @override
  double perform(String anim, double seconds) {
    if (game.reducedMotion) return 0;
    _left = math.max(2.4, seconds);
    _clock = 0;
    return _left;
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (_left > 0) {
      _left -= dt;
      _clock += dt;
    }
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    if (_left <= 0) return;
    final fade = math.min(1.0, _left / 0.6);
    // Arms up across the rows.
    final arm = Paint()
      ..color = Color.lerp(
        KathaInk.ink,
        KathaInk.skyline,
        0.3,
      )!.withValues(alpha: fade)
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 14; i++) {
      final x = 18.0 + i * 28;
      final y = 150.0 + (i % 3) * 18;
      final wave = math.sin(_clock * 10 + i) * 4;
      canvas.drawLine(Offset(x, y), Offset(x + wave, y - 18), arm);
    }
    // Confetti tumbling down.
    final colours = [
      KathaInk.paper,
      KathaInk.marigold,
      KathaInk.brick,
      KathaInk.teal,
    ];
    for (var i = 0; i < 46; i++) {
      final x = (i * 53.0) % 400 + math.sin(_clock * 3 + i) * 6;
      final y = ((i * 37.0) % 120 + _clock * 60) % 220;
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(_clock * 4 + i);
      canvas.drawRect(
        const Rect.fromLTWH(-2, -1, 4, 2),
        Paint()..color = colours[i % colours.length].withValues(alpha: fade),
      );
      canvas.restore();
    }
  }
}
