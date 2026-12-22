import 'package:material_ui/material_ui.dart';

import '../data/models.dart';
import '../data/sample_data.dart';

/// Everything the user can change. Lives in memory only.
class AppState extends ChangeNotifier {
  static const maxCups = 10;
  static const cupLitres = .25;

  bool _dark = false;
  int _cups = 6;
  int _stepTarget = 9000;
  int _minuteTarget = 45;
  double _sleepTarget = 8;
  final List<Activity> _added = [];

  bool get dark => _dark;
  int get cups => _cups;
  int get stepTarget => _stepTarget;
  int get minuteTarget => _minuteTarget;
  double get sleepTarget => _sleepTarget;

  /// Sessions finished in the app come before the sample ones.
  List<Activity> get activities => [..._added.reversed, ...Sample.activities];

  /// Sessions finished since the app started.
  List<Activity> get added => List.unmodifiable(_added);

  int get _addedMinutes => _added.fold(0, (sum, a) => sum + a.minutes);

  int get todayMinutes => Sample.december.last + _addedMinutes;

  /// Training minutes for each day of December so far.
  List<int> get december => [
    ...Sample.december.take(Sample.december.length - 1),
    todayMinutes,
  ];

  /// The last seven days, ending today.
  List<int> get week => december.sublist(december.length - 7);

  int get decemberSessions => Sample.december.where((m) => m > 0).length + _added.length;

  /// Running and cycling, the sports the challenge counts.
  double get _addedKm => _added
      .where((a) => a.sport == Sport.run || a.sport == Sport.bike)
      .fold(0, (sum, a) => sum + a.km);

  double get decemberKm => Sample.decemberKm + _addedKm;

  double get yearHours => Sample.months.fold(0.0, (a, b) => a + b) + _addedMinutes / 60;
  int get yearSessions => Sample.yearSessions + _added.length;
  double get yearKm => Sample.yearKm + _addedKm;

  /// The December challenge, furthest first.
  List<Rival> get standings =>
      [...Sample.rivals, (name: 'Raka (kamu)', km: decemberKm, me: true)]
        ..sort((a, b) => b.km.compareTo(a.km));

  int get rank => standings.indexWhere((r) => r.me) + 1;

  double get stepProgress => (Sample.steps / _stepTarget).clamp(0, 1);
  double get minuteProgress => (todayMinutes / _minuteTarget).clamp(0, 1);
  double get sleepProgress => (Sample.sleepMinutes / 60 / _sleepTarget).clamp(0, 1);

  void toggleDark() {
    _dark = !_dark;
    notifyListeners();
  }

  void addCup() {
    if (_cups == maxCups) return;
    _cups++;
    notifyListeners();
  }

  void changeStepTarget(int by) {
    _stepTarget = (_stepTarget + by).clamp(1000, 30000);
    notifyListeners();
  }

  void changeMinuteTarget(int by) {
    _minuteTarget = (_minuteTarget + by).clamp(10, 180);
    notifyListeners();
  }

  void changeSleepTarget(double by) {
    _sleepTarget = (_sleepTarget + by).clamp(5, 10);
    notifyListeners();
  }

  void addActivity(Activity activity) {
    _added.add(activity);
    notifyListeners();
  }
}

class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child})
    : super(notifier: state);

  /// Rebuilds the caller whenever the state changes.
  static AppState watch(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;

  /// For callbacks, where no rebuild is wanted.
  static AppState read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<AppScope>()!.notifier!;
}
