/// Indonesian number and duration formats. Kept by hand: the app only needs
/// these few, so it does not pull in a localisation package.
library;

/// 9000 becomes `9.000`.
String thousands(int value) => value.toString().replaceAllMapped(
  RegExp(r'\B(?=(\d{3})+(?!\d))'),
  (_) => '.',
);

/// 1.50 becomes `1,5`; [fixed] keeps every digit.
String decimal(double value, {int digits = 2, bool fixed = false}) {
  var text = value.toStringAsFixed(digits);
  if (!fixed && text.contains('.')) {
    text = text.replaceFirst(RegExp(r'\.?0+$'), '');
  }
  return text.replaceFirst('.', ',');
}

/// 318 becomes `5j 18m`, 38 becomes `38 mnt`.
String hoursMinutes(int minutes) => minutes >= 60
    ? '${minutes ~/ 60}j ${(minutes % 60).toString().padLeft(2, '0')}m'
    : '$minutes mnt';

/// 2727 becomes `45:27`.
String clockTime(int seconds) {
  final h = seconds ~/ 3600, m = seconds ~/ 60 % 60, s = seconds % 60;
  final ss = s.toString().padLeft(2, '0');
  return h > 0 ? '$h:${m.toString().padLeft(2, '0')}:$ss' : '$m:$ss';
}

/// 340 becomes `5'40"`.
String pace(int seconds) => "${seconds ~/ 60}'${(seconds % 60).toString().padLeft(2, '0')}\"";
