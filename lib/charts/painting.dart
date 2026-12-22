import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Writes [text] with its top at [at]. [align] says which part of the text
/// sits on `at.dx`: -1 the left edge, 0 the middle, 1 the right edge.
void paintLabel(
  Canvas canvas,
  String text,
  Offset at,
  TextStyle style, {
  double align = -1,
  TextScaler scaler = TextScaler.noScaling,
  bool centerVertically = false,
}) {
  final painter = TextPainter(
    text: TextSpan(text: text, style: style),
    textDirection: TextDirection.ltr,
    textScaler: scaler,
  )..layout();
  painter.paint(
    canvas,
    at.translate(
      -painter.width * (align + 1) / 2,
      centerVertically ? -painter.height / 2 : 0,
    ),
  );
  painter.dispose();
}

void paintDashes(
  Canvas canvas,
  Offset from,
  Offset to,
  Paint paint, {
  double dash = 5,
  double gap = 4,
}) {
  final length = (to - from).distance, step = (to - from) / length;
  for (var at = 0.0; at < length; at += dash + gap) {
    canvas.drawLine(from + step * at, from + step * math.min(at + dash, length), paint);
  }
}

Paint strokePaint(Color color, double width, {bool round = true}) => Paint()
  ..color = color
  ..style = PaintingStyle.stroke
  ..strokeWidth = width
  ..strokeCap = round ? StrokeCap.round : StrokeCap.butt
  ..strokeJoin = StrokeJoin.round;

/// The first [fraction] of [path], measured along its length.
Path partOf(Path path, double fraction) {
  if (fraction >= 1) return path;
  final result = Path();
  if (fraction <= 0) return result;
  final metrics = path.computeMetrics().toList();
  var left = metrics.fold(0.0, (sum, m) => sum + m.length) * fraction;
  for (final metric in metrics) {
    if (left <= 0) break;
    result.addPath(metric.extractPath(0, math.min(left, metric.length)), Offset.zero);
    left -= metric.length;
  }
  return result;
}

/// Which of [count] equal columns the horizontal position [dx] falls in.
int columnAt(double dx, double width, int count) =>
    (dx / width * count).floor().clamp(0, count - 1);
