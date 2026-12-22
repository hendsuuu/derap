import 'dart:math' as math;

import '../state/app_state.dart';
import '../theme/format.dart';
import 'models.dart';
import 'sample_data.dart';

enum ReportRange {
  week('7 hari'),
  fourWeeks('4 minggu'),
  year('12 bulan');

  const ReportRange(this.label);
  final String label;
}

/// The training card, sport list and zone list of the analytics tab for one
/// range, with sessions finished in the app added on top of the sample data.
class TrainingReport {
  TrainingReport._({
    required this.values,
    required this.labels,
    required this.names,
    required this.max,
    required this.goal,
    required this.total,
    required this.delta,
    required this.deltaNote,
    required this.note,
    required this.barWidth,
    required this.format,
    required this.sports,
    required this.zones,
  });

  factory TrainingReport.of(AppState state, ReportRange range) {
    final extra = state.added;
    final extraMinutes = extra.fold(0, (sum, a) => sum + a.minutes);

    final sports = {...Sample.sportMinutes[range.index]};
    final zones = [...Sample.zoneMinutes[range.index]];
    for (final a in extra) {
      sports.update(a.sport, (m) => m + a.minutes, ifAbsent: () => a.minutes);
      for (var i = 0; i < zones.length; i++) {
        zones[i] += a.zones[i];
      }
    }
    final sorted = sports.entries.toList()..sort((a, b) => b.value.compareTo(a.value));

    TrainingReport build({
      required List<double> values,
      required List<String> labels,
      required List<String> names,
      required double step,
      required double floor,
      double? goal,
      required String total,
      required String delta,
      required String deltaNote,
      required String note,
      required double barWidth,
      required String Function(double) format,
    }) => TrainingReport._(
      values: values,
      labels: labels,
      names: names,
      max: math.max(floor, (values.reduce(math.max) / step).ceil() * step),
      goal: goal,
      total: total,
      delta: delta,
      deltaNote: deltaNote,
      note: note,
      barWidth: barWidth,
      format: format,
      sports: sorted,
      zones: zones,
    );

    switch (range) {
      case ReportRange.week:
        final week = state.week;
        final sum = week.fold(0, (a, b) => a + b);
        final change = sum - Sample.previousWeekMinutes;
        final reached = week.where((m) => m >= state.minuteTarget).length;
        return build(
          values: [for (final m in week) m.toDouble()],
          labels: Sample.weekdays,
          names: const [
            'Rabu 16 Des', 'Kamis 17 Des', 'Jumat 18 Des', 'Sabtu 19 Des', //
            'Minggu 20 Des', 'Senin 21 Des', 'Hari ini',
          ],
          step: 30,
          floor: 90,
          goal: state.minuteTarget.toDouble(),
          total: hoursMinutes(sum),
          delta: '${change < 0 ? '-' : '+'}${change.abs()} mnt',
          deltaNote: 'dari 7 hari sebelumnya',
          note:
              'Garis putus-putus: target ${state.minuteTarget} menit sehari. '
              'Tercapai $reached dari 7 hari.',
          barWidth: 22,
          format: (v) => '${v.round()} menit',
        );
      case ReportRange.fourWeeks:
        final weeks = [
          ...Sample.fourWeeks.take(3),
          Sample.fourWeeks.last + extraMinutes,
        ];
        final sum = weeks.fold(0, (a, b) => a + b);
        final goal = state.minuteTarget * 7;
        final growth = ((weeks.last / weeks.first - 1) * 100).round();
        return build(
          values: [for (final m in weeks) m.toDouble()],
          labels: const ['25/11', '2/12', '9/12', '16/12'],
          names: const [
            '25 Nov sampai 1 Des',
            '2 sampai 8 Des',
            '9 sampai 15 Des',
            '16 sampai 22 Des',
          ],
          step: 120,
          floor: 360,
          goal: goal.toDouble(),
          total: hoursMinutes(sum),
          delta: '+$growth%',
          deltaNote: 'sejak minggu pertama',
          note:
              'Garis putus-putus: target $goal menit seminggu. '
              'Minggu ini ${weeks.last >= goal ? 'tercapai' : 'belum tercapai'}.',
          barWidth: 24,
          format: (v) => hoursMinutes(v.round()),
        );
      case ReportRange.year:
        final months = [
          ...Sample.months.take(11),
          Sample.months.last + extraMinutes / 60,
        ];
        final sum = months.fold(0.0, (a, b) => a + b);
        return build(
          values: months,
          labels: const ['J', 'F', 'M', 'A', 'M', 'J', 'J', 'A', 'S', 'O', 'N', 'D'],
          names: const [
            'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni', 'Juli', 'Agustus', //
            'September', 'Oktober', 'November', 'Desember, sampai hari ini',
          ],
          step: 6,
          floor: 18,
          total: '${sum.round()} jam',
          delta: '${(sum / 12).round()} jam',
          deltaNote: 'rata-rata per bulan',
          note: 'November bulan paling aktif tahun ini.',
          barWidth: 14,
          format: (v) => '${decimal(v, digits: 1)} jam',
        );
    }
  }

  final List<double> values;
  final List<String> labels, names;
  final double max;
  final double? goal;
  final String total, delta, deltaNote, note;
  final double barWidth;
  final String Function(double) format;

  /// Minutes per sport, most first.
  final List<MapEntry<Sport, int>> sports;
  final List<int> zones;

  int get easyPercent => ((zones[0] + zones[1]) / zones.fold(0, (a, b) => a + b) * 100).round();
}
