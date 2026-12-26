import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';

/// A rounded shape standing on a solid lower edge, so cards and buttons look
/// like something you can press.
///
/// The themes in `theme_palette.dart` give it to every Material card and
/// button. Use `context.appCardShape()` where a widget needs its own accent.
class RaisedBorder extends OutlinedBorder {
  const RaisedBorder({
    required this.edge,
    required this.radius,
    this.depth = 3,
    this.sink = 0,
    super.side,
  });

  /// The colour of the lower edge.
  final Color edge;
  final double radius;

  /// How far the face stands above the bottom of the shape.
  final double depth;

  /// How far a press has pushed the face down. At [depth] it is flush.
  final double sink;

  RRect _outer(Rect rect) => RRect.fromLTRBR(
    rect.left,
    rect.top + sink,
    rect.right,
    rect.bottom,
    Radius.circular(radius),
  );

  RRect _face(Rect rect) => RRect.fromLTRBR(
    rect.left,
    rect.top + sink,
    rect.right,
    rect.bottom - depth + sink,
    Radius.circular(radius),
  );

  @override
  EdgeInsetsGeometry get dimensions =>
      EdgeInsets.all(side.width) + EdgeInsets.only(bottom: depth);

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) =>
      Path()..addRRect(_outer(rect));

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      Path()..addRRect(_face(rect).deflate(side.width));

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    final face = _face(rect);
    if (depth > sink) {
      canvas.drawDRRect(_outer(rect), face, Paint()..color = edge);
    }
    if (side.style == BorderStyle.solid && side.width > 0) {
      canvas.drawRRect(face.deflate(side.width / 2), side.toPaint());
    }
  }

  @override
  RaisedBorder copyWith({
    BorderSide? side,
    Color? edge,
    double? radius,
    double? depth,
    double? sink,
  }) => RaisedBorder(
    side: side ?? this.side,
    edge: edge ?? this.edge,
    radius: radius ?? this.radius,
    depth: depth ?? this.depth,
    sink: sink ?? this.sink,
  );

  @override
  RaisedBorder scale(double t) => RaisedBorder(
    side: side.scale(t),
    edge: edge,
    radius: radius * t,
    depth: depth * t,
    sink: sink * t,
  );

  @override
  ShapeBorder? lerpFrom(ShapeBorder? a, double t) =>
      a is RaisedBorder ? _lerp(a, this, t) : super.lerpFrom(a, t);

  @override
  ShapeBorder? lerpTo(ShapeBorder? b, double t) =>
      b is RaisedBorder ? _lerp(this, b, t) : super.lerpTo(b, t);

  static RaisedBorder _lerp(RaisedBorder a, RaisedBorder b, double t) =>
      RaisedBorder(
        side: BorderSide.lerp(a.side, b.side, t),
        edge: Color.lerp(a.edge, b.edge, t)!,
        radius: lerpDouble(a.radius, b.radius, t)!,
        depth: lerpDouble(a.depth, b.depth, t)!,
        sink: lerpDouble(a.sink, b.sink, t)!,
      );

  @override
  bool operator ==(Object other) =>
      other is RaisedBorder &&
      other.side == side &&
      other.edge == edge &&
      other.radius == radius &&
      other.depth == depth &&
      other.sink == sink;

  @override
  int get hashCode => Object.hash(side, edge, radius, depth, sink);
}
