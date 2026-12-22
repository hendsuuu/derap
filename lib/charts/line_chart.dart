import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/motion.dart';
import '../theme/palette.dart';
import 'painting.dart';

/// A smooth line that draws itself from left to right. Tap or drag to move
/// the marker.
class LineChart extends StatelessWidget {
  const LineChart({
    super.key,
    required this.values,
    required this.low,
    required this.high,
    required this.color,
    required this.selected,
    required this.onSelect,
    required this.label,
    this.markerColor,
    this.height = 130,
    this.sidePadding = 6,
    this.stroke = 2.5,
    this.grid = const [],
    this.goal,
    this.hairline = false,
  });

  final List<double> values;
  final double low, high;
  final Color color;
  final Color? markerColor;
  final int selected;
  final ValueChanged<int> onSelect;

  /// What a screen reader says, including the selected value.
  final String label;
  final double height, sidePadding, stroke;

  /// Values that get a horizontal rule.
  final List<double> grid;
  final double? goal;
  final bool hairline;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Semantics(
      container: true,
      label: label,
      child: LayoutBuilder(
        builder: (context, box) {
          void select(Offset at) {
            final usable = box.maxWidth - 2 * sidePadding;
            final i = ((at.dx - sidePadding) / usable * (values.length - 1)).round().clamp(
              0,
              values.length - 1,
            );
            if (i == selected) return;
            HapticFeedback.selectionClick();
            onSelect(i);
          }

          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: (d) => select(d.localPosition),
            onHorizontalDragUpdate: (d) => select(d.localPosition),
            child: Play(
              ms: 1100,
              builder: (context, clock, _) => CustomPaint(
                size: Size(box.maxWidth, height),
                painter: _LinePainter(this, clock.at(0, 1100), p),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _LinePainter extends CustomPainter {
  _LinePainter(this.chart, this.t, this.palette);

  final LineChart chart;
  final double t;
  final Palette palette;

  @override
  void paint(Canvas canvas, Size size) {
    const pad = 6.0;
    double y(double v) =>
        pad + (chart.high - v) / (chart.high - chart.low) * (size.height - 2 * pad);
    final n = chart.values.length;
    final step = (size.width - 2 * chart.sidePadding) / (n - 1);
    final points = [
      for (var i = 0; i < n; i++) Offset(chart.sidePadding + i * step, y(chart.values[i])),
    ];

    for (final v in chart.grid) {
      canvas.drawLine(Offset(0, y(v)), Offset(size.width, y(v)), strokePaint(palette.line, 1));
    }
    if (chart.goal case final goal?) {
      paintDashes(
        canvas,
        Offset(0, y(goal)),
        Offset(size.width, y(goal)),
        strokePaint(palette.ink2, 1.5, round: false),
      );
    }

    final line = smoothLine(points);
    final area = Path.from(line)
      ..lineTo(points.last.dx, size.height)
      ..lineTo(points.first.dx, size.height)
      ..close();
    canvas
      ..drawPath(area, Paint()..color = chart.color.withValues(alpha: .1 * t))
      ..drawPath(partOf(line, t), strokePaint(chart.color, chart.stroke));

    final at = points[chart.selected];
    // The marker belongs to the line, so it waits until the line has arrived.
    final seen = t == 1 ? 1.0 : ((t - at.dx / size.width) * 12).clamp(0.0, 1.0);
    if (seen == 0) return;
    if (chart.hairline) {
      canvas.drawLine(
        Offset(at.dx, 0),
        Offset(at.dx, size.height),
        strokePaint(palette.ink2.withValues(alpha: seen), 1),
      );
    }
    canvas
      ..drawCircle(at, 7.25 * seen, Paint()..color = palette.card)
      ..drawCircle(at, 4.75 * seen, Paint()..color = chart.markerColor ?? chart.color);
  }

  @override
  bool shouldRepaint(_LinePainter old) => true;
}

/// A Catmull-Rom curve through [points], as cubic Béziers.
Path smoothLine(List<Offset> points) {
  final path = Path()..moveTo(points.first.dx, points.first.dy);
  for (var i = 0; i < points.length - 1; i++) {
    final before = points[i == 0 ? 0 : i - 1], a = points[i], b = points[i + 1];
    final after = points[i + 2 < points.length ? i + 2 : points.length - 1];
    final c1 = a + (b - before) / 6, c2 = b - (after - a) / 6;
    path.cubicTo(c1.dx, c1.dy, c2.dx, c2.dy, b.dx, b.dy);
  }
  return path;
}

/// A bare trend line for cards, ending in a dot.
class Sparkline extends StatelessWidget {
  const Sparkline({super.key, required this.values, required this.color, this.height = 46});

  final List<double> values;
  final Color color;
  final double height;

  @override
  Widget build(BuildContext context) {
    final card = context.palette.card;
    return ExcludeSemantics(
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: Play(
          ms: 1100,
          builder: (context, clock, _) =>
              CustomPaint(painter: _SparkPainter(values, color, card, clock.at(0, 1100))),
        ),
      ),
    );
  }
}

class _SparkPainter extends CustomPainter {
  _SparkPainter(this.values, this.color, this.card, this.t);

  final List<double> values;
  final Color color, card;
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final low = values.reduce((a, b) => a < b ? a : b);
    final high = values.reduce((a, b) => a > b ? a : b);
    final area = const EdgeInsets.fromLTRB(3, 8, 7, 8).deflateRect(Offset.zero & size);
    final points = [
      for (final (i, v) in values.indexed)
        Offset(
          area.left + area.width * i / (values.length - 1),
          area.top + area.height * (high - v) / (high - low),
        ),
    ];
    final path = Path()..addPolygon(points, false);
    canvas.drawPath(partOf(path, t), strokePaint(color, 2));
    final dot = ((t - .9) * 10).clamp(0.0, 1.0);
    canvas
      ..drawCircle(points.last, 5.5 * dot, Paint()..color = card)
      ..drawCircle(points.last, 3.5 * dot, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_SparkPainter old) => old.t != t || old.color != color;
}
