import 'dart:ui' show PathMetric;

import 'package:flutter/material.dart';
import 'package:path_parsing/path_parsing.dart';
import 'package:words625/courses/alphabets/letter_strokes.dart';
import 'package:words625/views/theme.dart';

class TracingPad extends StatefulWidget {
  const TracingPad({required this.letter, required this.showGuides, super.key});
  final String letter;
  final bool showGuides;

  @override
  State<TracingPad> createState() => _TracingPadState();
}

class _TracingPadState extends State<TracingPad> {
  /// Drawn without guides until the stroke files have loaded, which is only
  /// ever the first letter opened.
  List<PathMetric> paths = const [];
  final ink = _Ink();
  int? pointer;
  int step = 0;
  int replay = 0;

  @override
  void initState() {
    super.initState();
    final strokes = LetterStrokes.instance.loaded(widget.letter);
    if (strokes != null) {
      paths = strokePaths(strokes);
    } else {
      LetterStrokes.instance.of(widget.letter).then((strokes) {
        if (mounted) setState(() => paths = strokePaths(strokes));
      });
    }
  }

  @override
  void dispose() {
    ink.dispose();
    super.dispose();
  }

  void clear() {
    pointer = null;
    ink.clear();
    setState(() {
      step = 0;
      replay++;
    });
  }

  @override
  Widget build(BuildContext context) {
    final guided = widget.showGuides && paths.isNotEmpty;
    final active = guided && step < paths.length;
    final color = context.appAccent;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: AspectRatio(
        aspectRatio: .75,
        child: Container(
          clipBehavior: Clip.antiAlias,
          decoration: ShapeDecoration(
            color: context.appSurface,
            shape: context.appCardShape(),
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (guided)
                Center(
                  child: FractionallySizedBox(
                    widthFactor: .84,
                    child: AspectRatio(
                      aspectRatio: 1,
                      child: _Guide(
                        key: ValueKey((step, replay)),
                        strokes: paths,
                        step: step,
                      ),
                    ),
                  ),
                )
              else
                Center(
                  child: FractionallySizedBox(
                    widthFactor: .7,
                    heightFactor: .7,
                    child: FittedBox(
                      child: Text(
                        widget.letter,
                        style: TextStyle(
                          color: color.withValues(alpha: .1),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
              RepaintBoundary(
                child: Listener(
                  behavior: HitTestBehavior.opaque,
                  onPointerDown: (event) {
                    if (pointer != null) return;
                    pointer = event.pointer;
                    ink.start(event.localPosition);
                  },
                  onPointerMove: (event) {
                    if (event.pointer == pointer) {
                      ink.extend(event.localPosition);
                    }
                  },
                  onPointerUp: (event) {
                    if (event.pointer != pointer) return;
                    pointer = null;
                    ink.extend(event.localPosition);
                    if (active) setState(() => step++);
                  },
                  onPointerCancel: (event) {
                    if (event.pointer == pointer) pointer = null;
                  },
                  child: CustomPaint(painter: _InkPainter(ink, color)),
                ),
              ),
              Positioned(
                top: 8,
                left: 8,
                right: 8,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    if (active)
                      Flexible(
                        child: TextButton.icon(
                          onPressed: () => setState(() => replay++),
                          icon: const Icon(Icons.replay_rounded, size: 18),
                          label: FittedBox(
                            child: Text(
                              'Stroke ${step + 1} of ${paths.length}',
                            ),
                          ),
                        ),
                      ),
                    if (!active) const Spacer(),
                    IconButton.filledTonal(
                      tooltip: 'Clear',
                      onPressed: clear,
                      icon: const Icon(Icons.refresh_rounded, size: 22),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Guide extends StatelessWidget {
  const _Guide({required this.strokes, required this.step, super.key});
  final List<PathMetric> strokes;
  final int step;

  @override
  Widget build(BuildContext context) {
    final still =
        MediaQuery.disableAnimationsOf(context) || step >= strokes.length;
    return RepaintBoundary(
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: still ? 1 : 0, end: 1),
        duration: const Duration(milliseconds: 1400),
        builder: (_, progress, _) => CustomPaint(
          painter: _GuidePainter(strokes, step, progress, context.appAccent),
        ),
      ),
    );
  }
}

class _GuidePainter extends CustomPainter {
  _GuidePainter(this.strokes, this.step, this.progress, this.color);
  final List<PathMetric> strokes;
  final int step;
  final double progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 100);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 7
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    for (final (i, stroke) in strokes.indexed) {
      paint.color = color.withValues(alpha: i == step ? .24 : .1);
      canvas.drawPath(stroke.extractPath(0, stroke.length), paint);
    }
    if (step >= strokes.length) return;
    final stroke = strokes[step];
    final origin = stroke.getTangentForOffset(0)!.position;
    final marker = Paint()..color = color;
    canvas.drawCircle(origin, 3.2, marker);
    if (stroke.length < 3) return;
    final distance = (stroke.length * progress).clamp(0.0, stroke.length);
    paint
      ..strokeWidth = 1.6
      ..color = color.withValues(alpha: .8);
    canvas.drawPath(stroke.extractPath(0, distance), paint);
    // Leave an arrow near the start after the demonstration, even on loops.
    final offset = progress == 1
        ? (stroke.length * .25).clamp(7.0, 20.0)
        : distance;
    final tip = stroke.getTangentForOffset(offset.clamp(0.0, stroke.length))!;
    canvas.save();
    canvas.translate(tip.position.dx, tip.position.dy);
    canvas.rotate(tip.vector.direction);
    canvas.drawPath(
      Path()
        ..moveTo(-3, -3)
        ..lineTo(3, 0)
        ..lineTo(-3, 3)
        ..close(),
      marker,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_GuidePainter old) =>
      old.progress != progress ||
      old.color != color ||
      old.step != step ||
      old.strokes != strokes;
}

// Repaint only the ink layer on pointer moves, without rebuilding the page.
class _Ink extends ChangeNotifier {
  final path = Path();
  void start(Offset p) {
    path
      ..moveTo(p.dx, p.dy)
      ..relativeLineTo(.01, 0);
    notifyListeners();
  }

  void extend(Offset p) {
    path.lineTo(p.dx, p.dy);
    notifyListeners();
  }

  void clear() {
    path.reset();
    notifyListeners();
  }
}

class _InkPainter extends CustomPainter {
  _InkPainter(this.ink, this.color) : super(repaint: ink);
  final _Ink ink;
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawPath(
      ink.path,
      Paint()
        ..color = color
        ..strokeWidth = 6
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke,
    );
  }

  @override
  bool shouldRepaint(_InkPainter old) => old.ink != ink || old.color != color;
}

/// A letter's strokes as measurable paths, one per stroke, in a 100-unit
/// square.
List<PathMetric> strokePaths(List<String> strokes) => [
  for (final stroke in strokes)
    ...() {
      final pen = _Pen();
      writeSvgPathDataToPath(stroke, pen);
      return pen.path.computeMetrics();
    }(),
];

class _Pen implements PathProxy {
  final path = Path();
  @override
  void moveTo(double x, double y) => path.moveTo(x, y);
  @override
  void lineTo(double x, double y) => path.lineTo(x, y);
  @override
  void cubicTo(
    double x1,
    double y1,
    double x2,
    double y2,
    double x3,
    double y3,
  ) => path.cubicTo(x1, y1, x2, y2, x3, y3);
  @override
  void close() => path.close();
}
