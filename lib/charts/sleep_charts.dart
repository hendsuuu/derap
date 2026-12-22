import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../data/models.dart';
import '../theme/motion.dart';
import '../theme/palette.dart';
import '../theme/type.dart';
import 'painting.dart';

/// When each night started and ended, on a clock that runs downwards.
class NightsChart extends StatelessWidget {
  const NightsChart({
    super.key,
    required this.bedtimes,
    required this.hours,
    required this.goal,
    required this.label,
  });

  static const gutter = 44.0;

  final List<double> bedtimes, hours;

  /// Nights at least this long get the stronger colour.
  final double goal;
  final String label;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final scaler = MediaQuery.textScalerOf(context);
    return Semantics(
      container: true,
      label: label,
      child: SizedBox(
        height: 170,
        width: double.infinity,
        child: Play(
          ms: 850,
          builder: (context, clock, _) =>
              CustomPaint(painter: _NightsPainter(this, clock, p, scaler)),
        ),
      ),
    );
  }
}

class _NightsPainter extends CustomPainter {
  _NightsPainter(this.chart, this.clock, this.palette, this.scaler);

  final NightsChart chart;
  final Clock clock;
  final Palette palette;
  final TextScaler scaler;

  @override
  void paint(Canvas canvas, Size size) {
    double y(double hour) => (hour - 21.5) / 10 * size.height;
    final text = Type.body(12, color: palette.ink2, height: 1.2);
    for (final hour in const [22, 25, 28, 31]) {
      final at = y(hour.toDouble());
      canvas.drawLine(
        Offset(NightsChart.gutter, at),
        Offset(size.width, at),
        strokePaint(palette.line, 1),
      );
      paintLabel(
        canvas,
        '${(hour % 24).toString().padLeft(2, '0')}.00',
        Offset(0, at),
        text,
        scaler: scaler,
        centerVertically: true,
      );
    }
    final slot = (size.width - NightsChart.gutter) / chart.hours.length;
    for (final (i, hours) in chart.hours.indexed) {
      final center = NightsChart.gutter + slot * (i + .5);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(
            center - 9,
            y(chart.bedtimes[i]),
            18,
            hours / 10 * size.height * clock.at(i * 40, 550),
          ),
          const Radius.circular(9),
        ),
        Paint()..color = hours >= chart.goal ? palette.sleepLong : palette.sleepShort,
      );
    }
  }

  @override
  bool shouldRepaint(_NightsPainter old) => true;
}

extension SleepStageStyle on SleepStage {
  String get label => const ['Terjaga', 'REM', 'Ringan', 'Dalam'][index];

  Color color(Palette p) => switch (this) {
    SleepStage.awake => p.move,
    SleepStage.rem => p.stages[1],
    SleepStage.light => p.stages[0],
    SleepStage.deep => p.stages[2],
  };
}

/// Sleep stages through one night. Tap a block to select it.
class Hypnogram extends StatelessWidget {
  const Hypnogram({
    super.key,
    required this.segments,
    required this.selected,
    required this.onSelect,
    required this.label,
  });

  static const gutter = 62.0;

  final List<SleepSegment> segments;
  final int selected;
  final ValueChanged<int> onSelect;
  final String label;

  int _at(double fraction) {
    final total = segments.fold(0, (sum, s) => sum + s.minutes);
    var left = fraction.clamp(0, 1) * total;
    for (final (i, s) in segments.indexed) {
      left -= s.minutes;
      if (left <= 0) return i;
    }
    return segments.length - 1;
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final scaler = MediaQuery.textScalerOf(context);
    return Semantics(
      container: true,
      label: label,
      child: LayoutBuilder(
        builder: (context, box) {
          void select(Offset at) {
            final i = _at((at.dx - gutter) / (box.maxWidth - gutter));
            if (i == selected) return;
            HapticFeedback.selectionClick();
            onSelect(i);
          }

          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: (d) => select(d.localPosition),
            onHorizontalDragUpdate: (d) => select(d.localPosition),
            child: SizedBox(
              height: 176,
              width: double.infinity,
              child: Play(
                ms: 1150,
                builder: (context, clock, _) =>
                    CustomPaint(painter: _HypnogramPainter(this, clock, p, scaler)),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _HypnogramPainter extends CustomPainter {
  _HypnogramPainter(this.chart, this.clock, this.palette, this.scaler);

  final Hypnogram chart;
  final Clock clock;
  final Palette palette;
  final TextScaler scaler;

  @override
  void paint(Canvas canvas, Size size) {
    const row = 44.0;
    final text = Type.body(12, color: palette.ink2, height: 1.2);
    for (final stage in SleepStage.values) {
      final top = stage.index * row;
      canvas.drawLine(Offset(0, top), Offset(size.width, top), strokePaint(palette.line, 1));
      paintLabel(
        canvas,
        stage.label,
        Offset(0, top + row / 2),
        text,
        scaler: scaler,
        centerVertically: true,
      );
    }

    final total = chart.segments.fold(0, (sum, s) => sum + s.minutes);
    final width = size.width - Hypnogram.gutter;
    var start = 0;
    RRect? ring;
    for (final (i, s) in chart.segments.indexed) {
      final rect = RRect.fromRectAndRadius(
        Rect.fromLTWH(
          Hypnogram.gutter + width * start / total,
          s.stage.index * row + 8,
          math.max(4, width * s.minutes / total - 1.5) * clock.at(i * 30, 700),
          28,
        ),
        const Radius.circular(5),
      );
      canvas.drawRRect(rect, Paint()..color = s.stage.color(palette));
      if (i == chart.selected) ring = rect.inflate(3);
      start += s.minutes;
    }
    if (ring != null) canvas.drawRRect(ring, strokePaint(palette.ink, 2));
  }

  @override
  bool shouldRepaint(_HypnogramPainter old) => true;
}

/// Last night in one line, for the home card.
class SleepStrip extends StatelessWidget {
  const SleepStrip({super.key, required this.segments});

  final List<SleepSegment> segments;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return ExcludeSemantics(
      child: SizedBox(
        height: 26,
        width: double.infinity,
        child: Play(
          ms: 550,
          builder: (context, clock, _) =>
              CustomPaint(painter: _StripPainter(segments, clock.at(0, 550), p)),
        ),
      ),
    );
  }
}

class _StripPainter extends CustomPainter {
  _StripPainter(this.segments, this.t, this.palette);

  final List<SleepSegment> segments;
  final double t;
  final Palette palette;

  @override
  void paint(Canvas canvas, Size size) {
    // Blocks of a few minutes would be slivers here.
    final shown = segments.where((s) => s.minutes >= 10).toList();
    final total = shown.fold(0, (sum, s) => sum + s.minutes);
    final usable = size.width - 2 * (shown.length - 1);
    var x = 0.0;
    for (final s in shown) {
      final width = usable * s.minutes / total;
      final share = switch (s.stage) {
        SleepStage.deep => 1.0,
        SleepStage.rem => .7,
        _ => .45,
      };
      final height = size.height * share * t;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, size.height - height, width, height),
          const Radius.circular(2),
        ),
        Paint()..color = s.stage.color(palette),
      );
      x += width + 2;
    }
  }

  @override
  bool shouldRepaint(_StripPainter old) => old.t != t || old.palette != palette;
}
