import 'dart:ui';

final _token = RegExp(r'[A-Za-z]|-?(?:\d*\.\d+|\d+)');

/// Turns SVG path data into a [Path].
///
/// Supports the commands the design uses: M L H V C S A Z, absolute and
/// relative, with repeated arguments. Arc flags must be separated by spaces.
Path parseSvgPath(String data) {
  final tokens = _token.allMatches(data).map((m) => m[0]!).toList();
  final path = Path();
  var i = 0;
  var command = '';
  var x = 0.0, y = 0.0, startX = 0.0, startY = 0.0;
  // Second control point of the previous curve, mirrored by S.
  double? controlX, controlY;

  double next() => double.parse(tokens[i++]);

  while (i < tokens.length) {
    if (RegExp('[A-Za-z]').hasMatch(tokens[i])) command = tokens[i++];
    final relative = command == command.toLowerCase();
    final dx = relative ? x : 0.0, dy = relative ? y : 0.0;
    var curved = false;

    switch (command.toUpperCase()) {
      case 'M':
        x = dx + next();
        y = dy + next();
        path.moveTo(x, y);
        startX = x;
        startY = y;
        // Further pairs after a move are lines.
        command = relative ? 'l' : 'L';
      case 'L':
        x = dx + next();
        y = dy + next();
        path.lineTo(x, y);
      case 'H':
        x = dx + next();
        path.lineTo(x, y);
      case 'V':
        y = dy + next();
        path.lineTo(x, y);
      case 'C' || 'S':
        final smooth = command.toUpperCase() == 'S';
        final x1 = smooth ? 2 * x - (controlX ?? x) : dx + next();
        final y1 = smooth ? 2 * y - (controlY ?? y) : dy + next();
        controlX = dx + next();
        controlY = dy + next();
        x = dx + next();
        y = dy + next();
        path.cubicTo(x1, y1, controlX, controlY, x, y);
        curved = true;
      case 'A':
        final radius = Radius.elliptical(next(), next());
        final rotation = next();
        final large = next() == 1, clockwise = next() == 1;
        x = dx + next();
        y = dy + next();
        path.arcToPoint(
          Offset(x, y),
          radius: radius,
          rotation: rotation,
          largeArc: large,
          clockwise: clockwise,
        );
      case 'Z':
        path.close();
        x = startX;
        y = startY;
      default:
        throw FormatException('Unsupported path command $command', data);
    }
    if (!curved) controlX = controlY = null;
  }
  return path;
}
