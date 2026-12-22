import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/motion.dart';
import '../theme/palette.dart';
import '../theme/type.dart';
import 'painting.dart';

/// Reports which column was tapped, ignoring the axis on the left.
class _ColumnTaps extends StatelessWidget {
  const _ColumnTaps({
    required this.count,
    required this.gutter,
    required this.onSelect,
    required this.label,
    required this.child,
  });

  final int count;
  final double gutter;
  final ValueChanged<int> onSelect;
  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    label: label,
    child: LayoutBuilder(
      builder: (context, box) => GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapUp: (d) {
          HapticFeedback.selectionClick();
          onSelect(columnAt(d.localPosition.dx - gutter, box.maxWidth - gutter, count));
        },
        child: SizedBox(width: double.infinity, child: child),
      ),
    ),
  );
}

/// The row of names under a column chart.
class ColumnLabels extends StatelessWidget {
  const ColumnLabels(this.labels, {super.key, this.gutter = 0, this.selected});

  final List<String> labels;
  final double gutter;
  final int? selected;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return ExcludeSemantics(
      child: Padding(
        padding: EdgeInsets.only(left: gutter),
        child: Row(
          children: [
            for (final (i, label) in labels.indexed)
              Expanded(
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  softWrap: false,
                  overflow: TextOverflow.visible,
                  style: Type.body(
                    12,
                    weight: i == selected ? 700 : 400,
                    color: i == selected ? p.ink : p.ink2,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Vertical bars from a common baseline, with an optional dashed goal.
class BarChart extends StatelessWidget {
  const BarChart({
    super.key,
    required this.values,
    required this.max,
    required this.barWidth,
    required this.selected,
    required this.onSelect,
    required this.label,
    this.goal,
    this.replay,
  });

  static const gutter = 30.0;

  final List<double> values;
  final double max, barWidth;
  final double? goal;
  final int selected;
  final ValueChanged<int> onSelect;
  final String label;
  final Object? replay;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final scaler = MediaQuery.textScalerOf(context);
    return _ColumnTaps(
      count: values.length,
      gutter: gutter,
      onSelect: onSelect,
      label: label,
      child: SizedBox(
        height: 176,
        child: Play(
          ms: 550 + 40 * values.length,
          replay: replay,
          builder: (context, clock, _) =>
              CustomPaint(painter: _BarPainter(this, clock, p, scaler)),
        ),
      ),
    );
  }
}

class _BarPainter extends CustomPainter {
  _BarPainter(this.chart, this.clock, this.palette, this.scaler);

  final BarChart chart;
  final Clock clock;
  final Palette palette;
  final TextScaler scaler;

  @override
  void paint(Canvas canvas, Size size) {
    const top = 20.0;
    final plot = size.height - top;
    double y(double v) => top + plot * (1 - v / chart.max);

    final text = Type.body(12, color: palette.ink2, height: 1.2);
    for (var i = 0; i <= 3; i++) {
      final v = chart.max * i / 3;
      canvas.drawLine(Offset(0, y(v)), Offset(size.width, y(v)), strokePaint(palette.line, 1));
      paintLabel(
        canvas,
        '${v.round()}',
        Offset(0, y(v) - scaler.scale(12) * 1.2 - 2),
        text,
        scaler: scaler,
      );
    }

    final slot = (size.width - BarChart.gutter) / chart.values.length;
    for (final (i, v) in chart.values.indexed) {
      final center = BarChart.gutter + slot * (i + .5);
      final height = plot * v / chart.max * clock.at(i * 40, 550);
      canvas.drawRRect(
        RRect.fromRectAndCorners(
          Rect.fromLTWH(
            center - chart.barWidth / 2,
            size.height - height,
            chart.barWidth,
            height,
          ),
          topLeft: const Radius.circular(4),
          topRight: const Radius.circular(4),
        ),
        Paint()..color = i == chart.selected ? palette.accent : palette.bar,
      );
    }
    if (chart.goal case final goal?) {
      paintDashes(
        canvas,
        Offset(BarChart.gutter, y(goal)),
        Offset(size.width, y(goal)),
        strokePaint(palette.ink2, 1.5, round: false),
      );
    }
  }

  @override
  bool shouldRepaint(_BarPainter old) => true;
}

/// Distance run each week in front of the distance planned.
class PlanChart extends StatelessWidget {
  const PlanChart({
    super.key,
    required this.planned,
    required this.done,
    required this.onSelect,
    required this.label,
  });

  final List<int> planned, done;
  final ValueChanged<int> onSelect;
  final String label;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return _ColumnTaps(
      count: planned.length,
      gutter: 0,
      onSelect: onSelect,
      label: label,
      child: SizedBox(
        height: 140,
        child: Play(
          ms: 950,
          builder: (context, clock, _) => CustomPaint(
            painter: _PlanPainter(planned, done, clock, p),
          ),
        ),
      ),
    );
  }
}

class _PlanPainter extends CustomPainter {
  _PlanPainter(this.planned, this.done, this.clock, this.palette);

  final List<int> planned, done;
  final Clock clock;
  final Palette palette;

  @override
  void paint(Canvas canvas, Size size) {
    final slot = size.width / planned.length;
    void bar(int i, double km, Color color) => canvas.drawRRect(
      RRect.fromRectAndCorners(
        Rect.fromLTWH(
          slot * (i + .5) - 10,
          size.height * (1 - km / 25),
          20,
          size.height * km / 25,
        ),
        topLeft: const Radius.circular(4),
        topRight: const Radius.circular(4),
      ),
      Paint()..color = color,
    );
    for (var i = 0; i < planned.length; i++) {
      bar(i, planned[i].toDouble(), palette.fill);
      if (done[i] > 0) bar(i, done[i] * clock.at(i * 50, 550), palette.graph);
    }
    canvas.drawLine(
      Offset(0, size.height),
      Offset(size.width, size.height),
      strokePaint(palette.line, 1),
    );
  }

  @override
  bool shouldRepaint(_PlanPainter old) => true;
}

/// One span per column, such as lowest to highest heart rate in an hour.
class RangeChart extends StatelessWidget {
  const RangeChart({
    super.key,
    required this.ranges,
    required this.low,
    required this.high,
    required this.grid,
    required this.color,
    required this.selected,
    required this.onSelect,
    required this.label,
  });

  static const gutter = 32.0;

  final List<(int, int)> ranges;
  final double low, high;
  final List<int> grid;
  final Color color;
  final int selected;
  final ValueChanged<int> onSelect;
  final String label;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final scaler = MediaQuery.textScalerOf(context);
    return _ColumnTaps(
      count: ranges.length,
      gutter: gutter,
      onSelect: onSelect,
      label: label,
      child: SizedBox(
        height: 180,
        child: Play(
          ms: 950,
          builder: (context, clock, _) =>
              CustomPaint(painter: _RangePainter(this, clock, p, scaler)),
        ),
      ),
    );
  }
}

class _RangePainter extends CustomPainter {
  _RangePainter(this.chart, this.clock, this.palette, this.scaler);

  final RangeChart chart;
  final Clock clock;
  final Palette palette;
  final TextScaler scaler;

  @override
  void paint(Canvas canvas, Size size) {
    double y(num v) => (chart.high - v) / (chart.high - chart.low) * (size.height - 1);
    final text = Type.body(12, color: palette.ink2, height: 1.2);
    for (final v in chart.grid) {
      canvas.drawLine(
        Offset(RangeChart.gutter, y(v)),
        Offset(size.width, y(v)),
        strokePaint(palette.line, 1),
      );
      paintLabel(canvas, '$v', Offset(0, y(v)), text, scaler: scaler, centerVertically: true);
    }
    final slot = (size.width - RangeChart.gutter) / chart.ranges.length;
    final width = math.min(10.0, slot * .7);
    for (final (i, (low, high)) in chart.ranges.indexed) {
      final span = math.max(10.0, y(low) - y(high)) * clock.at(i * 25, 550);
      final bottom = math.max(y(low), y(high) + 10);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(
            RangeChart.gutter + slot * (i + .5) - width / 2,
            bottom - span,
            width,
            span,
          ),
          Radius.circular(width / 2),
        ),
        Paint()..color = chart.color.withValues(alpha: i == chart.selected ? 1 : .6),
      );
    }
  }

  @override
  bool shouldRepaint(_RangePainter old) => true;
}
