import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/motion.dart';
import '../theme/palette.dart';
import '../theme/type.dart';
import 'painting.dart';

/// Weeks as columns, Monday to Sunday as rows, darker for more training.
class Heatmap extends StatelessWidget {
  const Heatmap({
    super.key,
    required this.levels,
    required this.selected,
    required this.onSelect,
    required this.label,
  });

  static const _cell = 20.0, _gap = 3.0, _gutter = 30.0;

  /// 0 for a rest day, 1 to 5 for training load, oldest first.
  final List<int> levels;
  final int selected;
  final ValueChanged<int> onSelect;
  final String label;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final scaler = MediaQuery.textScalerOf(context);
    final weeks = (levels.length / 7).ceil();
    return Semantics(
      container: true,
      label: label,
      child: LayoutBuilder(
        builder: (context, box) => GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapUp: (d) {
            final week = columnAt(d.localPosition.dx - _gutter, box.maxWidth - _gutter, weeks);
            final day = (d.localPosition.dy / (_cell + _gap)).floor().clamp(0, 6);
            final i = week * 7 + day;
            if (i >= levels.length) return;
            HapticFeedback.selectionClick();
            onSelect(i);
          },
          child: Play(
            ms: 600,
            builder: (context, clock, _) => CustomPaint(
              size: Size(box.maxWidth, 7 * _cell + 6 * _gap),
              painter: _HeatmapPainter(levels, selected, clock.at(0, 600), p, scaler),
            ),
          ),
        ),
      ),
    );
  }
}

class _HeatmapPainter extends CustomPainter {
  _HeatmapPainter(this.levels, this.selected, this.t, this.palette, this.scaler);

  final List<int> levels;
  final int selected;
  final double t;
  final Palette palette;
  final TextScaler scaler;

  @override
  void paint(Canvas canvas, Size size) {
    const pitch = Heatmap._cell + Heatmap._gap;
    final text = Type.body(12, color: palette.ink2, height: 1.2);
    for (final (row, name) in const [(0, 'Sen'), (2, 'Rab'), (4, 'Jum'), (6, 'Min')]) {
      paintLabel(
        canvas,
        name,
        Offset(0, row * pitch + Heatmap._cell / 2),
        text,
        scaler: scaler,
        centerVertically: true,
      );
    }
    final weeks = (levels.length / 7).ceil();
    final slot = (size.width - Heatmap._gutter + Heatmap._gap) / weeks;
    RRect cell(int i) => RRect.fromRectAndRadius(
      Rect.fromLTWH(
        Heatmap._gutter + (i ~/ 7) * slot,
        (i % 7) * pitch,
        slot - Heatmap._gap,
        Heatmap._cell,
      ),
      const Radius.circular(5),
    );
    for (final (i, level) in levels.indexed) {
      final color = level == 0 ? palette.fill : palette.heat[level - 1];
      canvas.drawRRect(cell(i), Paint()..color = color.withValues(alpha: t));
    }
    canvas.drawRRect(
      cell(selected).inflate(.75),
      strokePaint(palette.accent.withValues(alpha: t), 2.5),
    );
  }

  @override
  bool shouldRepaint(_HeatmapPainter old) => true;
}
