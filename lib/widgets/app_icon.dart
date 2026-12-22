import 'package:material_ui/material_ui.dart';

import '../theme/icons.dart';
import 'svg_path.dart';

/// Draws an [IconShape] in the current text colour, or in [color].
class AppIcon extends StatelessWidget {
  const AppIcon(this.shape, {super.key, this.size = 22, this.stroke = 1.75, this.color});

  final IconShape shape;
  final double size;

  /// Line width on the icon's own 24 x 24 grid.
  final double stroke;
  final Color? color;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(
      size: Size.square(size),
      painter: _IconPainter(shape, stroke, color ?? DefaultTextStyle.of(context).style.color!),
    ),
  );
}

class _IconPainter extends CustomPainter {
  _IconPainter(this.shape, this.stroke, this.color);

  final IconShape shape;
  final double stroke;
  final Color color;

  static final _cache = <String, Path>{};
  static Path _path(String data) => _cache.putIfAbsent(data, () => parseSvgPath(data));

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 24);
    final line = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    for (final data in shape.strokes) {
      canvas.drawPath(_path(data), line);
    }
    for (final data in shape.solids) {
      canvas
        ..drawPath(_path(data), Paint()..color = color)
        ..drawPath(_path(data), line);
    }
  }

  @override
  bool shouldRepaint(_IconPainter old) =>
      old.shape != shape || old.color != color || old.stroke != stroke;
}
