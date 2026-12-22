import 'package:material_ui/material_ui.dart';

import '../theme/motion.dart';
import '../theme/type.dart';
import 'painting.dart';

/// A stadium-shaped lap that starts at the finish line, bottom right, and runs
/// counter-clockwise like a real track.
Path lapPath(Rect rect) {
  final r = Radius.circular(rect.height / 2);
  final left = rect.left + rect.height / 2, right = rect.right - rect.height / 2;
  return Path()
    ..moveTo(right, rect.bottom)
    ..arcToPoint(Offset(right, rect.top), radius: r, clockwise: false)
    ..lineTo(left, rect.top)
    ..arcToPoint(Offset(left, rect.bottom), radius: r, clockwise: false)
    ..close();
}

/// The three daily lanes: movement inside, training in the middle, sleep
/// outside.
class DailyTrack extends StatelessWidget {
  const DailyTrack({
    super.key,
    required this.progress,
    required this.colors,
    required this.numberColors,
    required this.bed,
    required this.finish,
    required this.child,
  });

  static const _size = Size(350, 196);

  /// Three values from 0 to 1, inner lane first.
  final List<double> progress;
  final List<Color> colors, numberColors;
  final Color bed, finish;

  /// Sits on the grass in the middle.
  final Widget child;

  @override
  Widget build(BuildContext context) => FittedBox(
    fit: BoxFit.fitWidth,
    child: SizedBox.fromSize(
      size: _size,
      child: Stack(
        children: [
          Positioned.fill(
            child: Play(
              ms: 1400,
              builder: (context, clock, _) => CustomPaint(
                painter: _DailyTrackPainter(
                  [
                    for (final (i, value) in progress.indexed)
                      value * clock.at((2 - i) * 150, 1100),
                  ],
                  colors,
                  numberColors,
                  bed,
                  finish,
                ),
              ),
            ),
          ),
          Positioned(left: 62, right: 62, top: 56, height: 84, child: Center(child: child)),
        ],
      ),
    ),
  );
}

class _DailyTrackPainter extends CustomPainter {
  _DailyTrackPainter(this.progress, this.colors, this.numberColors, this.bed, this.finish);

  final List<double> progress;
  final List<Color> colors, numberColors;
  final Color bed, finish;

  static const _stroke = 15.0;

  @override
  void paint(Canvas canvas, Size size) {
    for (var lane = 0; lane < 3; lane++) {
      final inset = 8.5 + 19.0 * (2 - lane);
      final path = lapPath((Offset.zero & size).deflate(inset));
      canvas.drawPath(path, strokePaint(bed, _stroke));
      if (progress[lane] > 0) {
        canvas.drawPath(partOf(path, progress[lane]), strokePaint(colors[lane], _stroke));
      }
    }
    canvas.drawLine(
      const Offset(252, 141),
      const Offset(252, 196),
      strokePaint(finish, 2.5, round: false),
    );
    for (var lane = 0; lane < 3; lane++) {
      paintLabel(
        canvas,
        '${lane + 1}',
        Offset(261, 149.5 + 19 * lane),
        Type.figure(13, weight: FontWeight.w700, color: numberColors[lane]),
        align: 0,
        centerVertically: true,
      );
    }
  }

  @override
  bool shouldRepaint(_DailyTrackPainter old) => true;
}

/// One small lap, for a day in the streak.
class MiniLap extends StatelessWidget {
  const MiniLap({
    super.key,
    required this.progress,
    required this.color,
    required this.bed,
    this.delay = 0,
    this.width = 42,
  });

  final double progress;
  final Color color, bed;
  final int delay;
  final double width;

  @override
  Widget build(BuildContext context) => Play(
    ms: delay + 1100,
    builder: (context, clock, _) => CustomPaint(
      size: Size(width, width * 2 / 3),
      painter: LapPainter(progress * clock.at(delay, 1100), color, bed, stroke: 5),
    ),
  );
}

/// A single lap with a bed and a filled part.
class LapPainter extends CustomPainter {
  LapPainter(this.progress, this.color, this.bed, {required this.stroke, this.finish});

  final double progress;
  final Color color, bed;
  final double stroke;
  final Color? finish;

  @override
  void paint(Canvas canvas, Size size) {
    final path = lapPath((Offset.zero & size).deflate(stroke / 2 + .5));
    canvas.drawPath(path, strokePaint(bed, stroke));
    if (progress > 0) canvas.drawPath(partOf(path, progress), strokePaint(color, stroke));
    if (finish != null) {
      final x = size.width - size.height / 2;
      canvas.drawLine(
        Offset(x, size.height - stroke - 4),
        Offset(x, size.height),
        strokePaint(finish!, 2.5, round: false),
      );
    }
  }

  @override
  bool shouldRepaint(LapPainter old) =>
      old.progress != progress || old.color != color || old.bed != bed;
}

/// The logo: three lanes bending into the letter D. Also the splash artwork.
class LogoLanes extends StatelessWidget {
  const LogoLanes({
    super.key,
    required this.background,
    required this.lanes,
    required this.numbers,
  });

  final Color background;
  final List<Color> lanes, numbers;

  @override
  Widget build(BuildContext context) => Play(
    ms: 1500,
    builder: (context, clock, _) => CustomPaint(
      size: Size.infinite,
      painter: _LogoPainter(clock, background, lanes, numbers),
    ),
  );
}

class _LogoPainter extends CustomPainter {
  _LogoPainter(this.clock, this.background, this.lanes, this.numbers);

  final Clock clock;
  final Color background;
  final List<Color> lanes, numbers;

  /// How far each lane has been run, inner lane first.
  static const _reach = [.58, .74, .88];

  Path _bend(double radius) => Path()
    ..moveTo(-30, 354 + radius)
    ..lineTo(90, 354 + radius)
    ..arcToPoint(Offset(90, 354 - radius), radius: Radius.circular(radius), clockwise: false)
    ..lineTo(-30, 354 - radius);

  @override
  void paint(Canvas canvas, Size size) {
    // Drawn on a 390 x 844 screen, then fitted to the real one.
    final scale = size.width / 390;
    canvas
      ..scale(scale)
      ..translate(0, (size.height / scale - 844) * .4);

    const white = Color(0xFFFFFFFF);
    for (var lane = 0; lane < 3; lane++) {
      final path = _bend(114 + 52.0 * lane);
      canvas
        ..drawPath(path, strokePaint(white.withValues(alpha: .12), 44, round: false))
        ..drawPath(
          partOf(path, _reach[lane] * clock.at((2 - lane) * 140, 1100)),
          strokePaint(lanes[lane], 44, round: false),
        );
    }
    for (var edge = 0; edge < 4; edge++) {
      canvas.drawPath(
        _bend(88 + 52.0 * edge),
        strokePaint(white.withValues(alpha: .3), 1.5, round: false),
      );
    }
    canvas.drawLine(
      const Offset(70, 442),
      const Offset(70, 598),
      strokePaint(background, 5, round: false),
    );
    final fade = clock.at(350, 600);
    for (var lane = 0; lane < 3; lane++) {
      paintLabel(
        canvas,
        '${lane + 1}',
        Offset(38, 468 + 52.0 * lane),
        Type.figure(
          30,
          weight: FontWeight.w700,
          color: numbers[lane].withValues(alpha: fade),
        ),
        align: 0,
        centerVertically: true,
      );
    }
  }

  @override
  bool shouldRepaint(_LogoPainter old) => true;
}
