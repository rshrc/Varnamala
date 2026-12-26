import 'package:flutter/material.dart';
import 'package:words625/views/theme.dart';

/// A small sign beside a stop on the path. It stands on a solid lower edge
/// like the buttons, and needs no plate behind it.
class CourseBadge extends StatelessWidget {
  /// A speech bubble whose tail points at the stop: someone is talking there.
  const CourseBadge.discussion({required this.onTap, super.key}) : _tip = false;

  /// A light bulb, for the note Maya left about this course.
  const CourseBadge.tip({required this.onTap, super.key}) : _tip = true;

  final VoidCallback? onTap;
  final bool _tip;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: _tip ? 'Course tip' : 'Course discussion',
    onPressed: onTap,
    icon: _tip
        ? Stack(
            children: [
              Transform.translate(
                offset: const Offset(0, 2.5),
                child: Icon(
                  Icons.lightbulb_rounded,
                  size: 32,
                  color: edgeColorFor(VarnamalaTheme.leagueGold),
                ),
              ),
              const Icon(
                Icons.lightbulb_rounded,
                size: 32,
                color: VarnamalaTheme.leagueGold,
              ),
            ],
          )
        : CustomPaint(
            size: const Size(36, 32),
            painter: _BubblePainter(
              face: context.appAccent,
              dots: context.appOn(context.appAccent),
            ),
          ),
  );
}

class _BubblePainter extends CustomPainter {
  const _BubblePainter({required this.face, required this.dots});

  final Color face;
  final Color dots;

  @override
  void paint(Canvas canvas, Size size) {
    // Joined, not overlaid, so the tail leaves no gap where the two overlap.
    final bubble = Path.combine(
      PathOperation.union,
      Path()..addRRect(
        RRect.fromLTRBR(0, 0, size.width, 23, const Radius.circular(11)),
      ),
      Path()
        ..moveTo(17, 20)
        ..quadraticBezierTo(22, 27.5, 30, 28.5)
        ..quadraticBezierTo(27.5, 24, 30, 17)
        ..close(),
    );
    canvas
      ..drawPath(
        bubble.shift(const Offset(0, 3)),
        Paint()..color = edgeColorFor(face),
      )
      ..drawPath(bubble, Paint()..color = face);
    for (final x in const [10.0, 18.0, 26.0]) {
      canvas.drawCircle(Offset(x, 11.5), 2.6, Paint()..color = dots);
    }
  }

  @override
  bool shouldRepaint(_BubblePainter old) =>
      old.face != face || old.dots != dots;
}
