import '../theme/icons.dart';

enum Sport {
  run('Lari', AppIcons.run, secondsPerKm: 341, kcalPerMinute: 11.6),
  bike('Sepeda', AppIcons.bike, secondsPerKm: 140, kcalPerMinute: 8.4),
  badminton('Badminton', AppIcons.badminton, kcalPerMinute: 7.6),
  gym('Gym', AppIcons.gym, kcalPerMinute: 5.6),
  swim('Renang', AppIcons.swim, secondsPerKm: 1200, kcalPerMinute: 9.1),
  yoga('Yoga', AppIcons.yoga, kcalPerMinute: 3);

  const Sport(this.label, this.icon, {this.secondsPerKm, required this.kcalPerMinute});

  final String label;
  final IconShape icon;

  /// Typical pace of the sample user, or null when distance means nothing.
  final int? secondsPerKm;
  final double kcalPerMinute;

  bool get hasDistance => secondsPerKm != null;
}

/// One number with its caption, as shown in a grid.
typedef Stat = ({String value, String label});

class Activity {
  const Activity({
    required this.sport,
    required this.title,
    required this.when,
    required this.date,
    required this.primary,
    required this.secondary,
    required this.minutes,
    required this.stats,
    required this.zones,
    required this.note,
    this.km = 0,
    this.splits = const [],
    this.hasRoute = false,
  });

  final Sport sport;
  final String title;

  /// Short form for lists, such as "Kemarin, 19.30".
  final String when;

  /// Long form for the detail page.
  final String date;
  final String primary, secondary;
  final int minutes;
  final List<Stat> stats;

  /// Minutes in heart rate zones 1 to 5.
  final List<int> zones;
  final String note;
  final double km;

  /// Seconds per completed kilometre.
  final List<int> splits;
  final bool hasRoute;
}

enum SleepStage { awake, rem, light, deep }

typedef SleepSegment = ({SleepStage stage, int minutes});

typedef Meal = ({String name, String when, int kcal});

typedef Macro = ({String name, int eaten, int target});

typedef PlanDay = ({
  String day,
  String date,
  String name,
  String detail,
  bool done,
  bool today,
});

typedef Rival = ({String name, double km, bool me});

typedef Award = ({String mark, String name, bool earned});
