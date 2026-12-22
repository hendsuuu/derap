import 'package:derap/data/models.dart';
import 'package:derap/data/sample_data.dart';
import 'package:derap/data/training_report.dart';
import 'package:derap/state/app_state.dart';
import 'package:derap/theme/format.dart';
import 'package:derap/widgets/svg_path.dart';
import 'package:flutter_test/flutter_test.dart';

int sum(Iterable<int> values) => values.fold(0, (a, b) => a + b);

void main() {
  group('sample data agrees with itself', () {
    test('the last seven days match the listed activities', () {
      final days = Sample.december.sublist(15);
      expect(Sample.activities.map((a) => a.minutes).toList().reversed, days);
      expect(sum(days), Sample.fourWeeks.last);
      expect(sum(Sample.december.sublist(8, 15)), Sample.previousWeekMinutes);
      expect(Sample.previousWeekMinutes, Sample.fourWeeks[2]);
    });

    test('sports and zones add up to the training time', () {
      final totals = [
        Sample.fourWeeks.last,
        sum(Sample.fourWeeks),
        (Sample.months.fold(0.0, (a, b) => a + b) * 60).round(),
      ];
      for (var i = 0; i < 3; i++) {
        expect(sum(Sample.sportMinutes[i].values), totals[i]);
        expect(sum(Sample.zoneMinutes[i]), totals[i]);
      }
      for (final a in Sample.activities) {
        expect(sum(a.zones), a.minutes, reason: a.title);
      }
      for (var zone = 0; zone < 5; zone++) {
        expect(sum(Sample.activities.map((a) => a.zones[zone])), Sample.zoneMinutes[0][zone]);
      }
    });

    test('December matches the last bar of the year', () {
      expect(sum(Sample.december) / 60, closeTo(Sample.months.last, .1));
    });

    test('splits fit the time of each run', () {
      const seconds = {'Lari panjang GBK': 2727, 'Lari interval': 1685};
      for (final a in Sample.activities.where((a) => a.splits.isNotEmpty)) {
        expect(a.splits.length, a.km.floor());
        final rest = seconds[a.title]! - sum(a.splits);
        expect(rest / (a.km - a.km.floor()), inInclusiveRange(270, 420), reason: a.title);
      }
    });

    test('the night adds up', () {
      final asleep = Sample.lastNight.where((s) => s.stage != SleepStage.awake);
      expect(sum(asleep.map((s) => s.minutes)), Sample.sleepMinutes);
      // 22.24 to 05.41
      expect(sum(Sample.lastNight.map((s) => s.minutes)), 437);
      expect(Sample.nights.last * 60, closeTo(Sample.sleepMinutes, 3));
      expect(Sample.bedtimes.last, closeTo(22.4, .01));
    });

    test('meals match the macros', () {
      final [protein, carbs, fat] = Sample.macros;
      expect(
        sum(Sample.meals.map((m) => m.kcal)),
        protein.eaten * 4 + carbs.eaten * 4 + fat.eaten * 9,
      );
    });
  });

  test('a finished session shows up in every total', () {
    final state = AppState();
    final before = TrainingReport.of(state, ReportRange.week);
    expect(before.total, '5j 18m');
    expect(state.decemberSessions, 19);
    expect(state.rank, 2);

    state.addActivity(
      const Activity(
        sport: Sport.run,
        title: 'Lari',
        when: '',
        date: '',
        primary: '',
        secondary: '',
        minutes: 60,
        stats: [],
        zones: [10, 20, 20, 10, 0],
        note: '',
        km: 20,
      ),
    );
    final after = TrainingReport.of(state, ReportRange.week);
    expect(after.total, '6j 18m');
    expect(after.values.last, 98);
    expect(after.max, greaterThanOrEqualTo(98));
    expect(after.sports.first.key, Sport.run);
    expect(after.zones[0], before.zones[0] + 10);
    expect(state.minuteProgress, 1);
    expect(state.decemberSessions, 20);
    expect(state.decemberKm, closeTo(81.8, .001));
    expect(state.rank, 1);
    expect(state.activities.first.title, 'Lari');
  });

  test('targets and cups stay in range', () {
    final state = AppState();
    for (var i = 0; i < 100; i++) {
      state
        ..addCup()
        ..changeStepTarget(-500)
        ..changeMinuteTarget(-5)
        ..changeSleepTarget(.5);
    }
    expect(state.cups, AppState.maxCups);
    expect(state.stepTarget, 1000);
    expect(state.minuteTarget, 10);
    expect(state.sleepTarget, 10);
    expect(state.minuteProgress, 1);
  });

  test('numbers read the Indonesian way', () {
    expect(thousands(9000), '9.000');
    expect(thousands(1234567), '1.234.567');
    expect(thousands(212), '212');
    expect(decimal(1.5), '1,5');
    expect(decimal(8), '8');
    expect(decimal(44, digits: 1, fixed: true), '44,0');
    expect(hoursMinutes(318), '5j 18m');
    expect(hoursMinutes(38), '38 mnt');
    expect(clockTime(2727), '45:27');
    expect(clockTime(5400), '1:30:00');
    expect(pace(341), '5\'41"');
  });

  group('svg paths', () {
    test('relative and absolute commands meet', () {
      final a = parseSvgPath('M10 10H20V20H10Z').getBounds();
      final b = parseSvgPath('m10 10h10v10h-10z').getBounds();
      expect(a, b);
      expect(a.width, 10);
    });

    test('arcs turn the asked way', () {
      final up = parseSvgPath('M0 0A5 5 0 0 1 10 0').getBounds();
      final down = parseSvgPath('M0 0A5 5 0 0 0 10 0').getBounds();
      expect(up.top, closeTo(-5, .1));
      expect(down.bottom, closeTo(5, .1));
    });

    test('unknown commands are refused', () {
      expect(() => parseSvgPath('M0 0Q1 1 2 2'), throwsFormatException);
    });
  });
}
