import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../charts/column_charts.dart';
import '../charts/heatmap.dart';
import '../charts/line_chart.dart';
import '../charts/sleep_charts.dart';
import '../data/sample_data.dart';
import '../data/training_report.dart';
import '../state/app_state.dart';
import '../theme/format.dart';
import '../theme/icons.dart';
import '../theme/palette.dart';
import '../theme/type.dart';
import '../widgets/app_icon.dart';
import '../widgets/common.dart';
import '../widgets/pressable.dart';
import 'body_page.dart';
import 'heart_page.dart';
import 'sleep_page.dart';

/// Training, heart, sleep and habits over time.
class AnalyticsPage extends StatefulWidget {
  const AnalyticsPage({super.key});

  @override
  State<AnalyticsPage> createState() => _AnalyticsPageState();
}

class _AnalyticsPageState extends State<AnalyticsPage> {
  ReportRange _range = ReportRange.week;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final report = TrainingReport.of(AppScope.watch(context), _range);
    final longest = report.zones.reduce(math.max);

    final sections = <Widget>[
      _TrainingCard(report: report, range: _range),
      CardBox(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 14,
          children: [
            const SectionTitle('Per olahraga'),
            for (final entry in report.sports)
              MeterRow(
                key: ValueKey(entry.key),
                name: entry.key.label,
                icon: entry.key.icon,
                value: entry.value / report.sports.first.value,
                text: hoursMinutes(entry.value),
                color: p.graph,
              ),
          ],
        ),
      ),
      _ChapterLink('Jantung', onTap: () => context.open(const HeartPage())),
      const _RestingHeartCard(),
      CardBox(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 14,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 4,
              children: [
                const SectionTitle('Zona intensitas'),
                Sub(
                  '${report.easyPercent}% waktumu di zona santai. '
                  'Itu bagus untuk daya tahan.',
                ),
              ],
            ),
            for (final (i, minutes) in report.zones.indexed)
              MeterRow(
                name: Sample.zoneNames[i],
                value: minutes / longest,
                text: hoursMinutes(minutes),
                color: p.zones[i],
              ),
          ],
        ),
      ),
      _ChapterLink('Tidur', onTap: () => context.open(const SleepPage())),
      const _SleepCard(),
      const _ChapterLink('Kebiasaan'),
      const _HabitCard(),
      CardBox(
        onTap: () => context.open(const BodyPage()),
        child: Row(
          spacing: 14,
          children: [
            AppIcon(AppIcons.scale, size: 24, color: p.icon),
            const Expanded(
              child: TwoLines('Berat badan', 'Turun 2,8 kg dalam 12 minggu', weight: 650),
            ),
            Text(
              '${decimal(Sample.weights.last, digits: 1, fixed: true)} kg',
              style: Type.figure(24),
            ),
          ],
        ),
      ),
    ];

    return Column(
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(20, topInset(context) + 8, 20, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 16,
            children: [
              Semantics(header: true, child: Text('Analitik', style: Type.title(34))),
              Segmented(
                options: [for (final range in ReportRange.values) range.label],
                selected: _range.index,
                onSelect: (i) => setState(() => _range = ReportRange.values[i]),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
            itemCount: sections.length,
            separatorBuilder: (_, _) => const SizedBox(height: 14),
            itemBuilder: (_, i) => sections[i],
          ),
        ),
      ],
    );
  }
}

/// The name of a group of cards, with a way into its detail page.
class _ChapterLink extends StatelessWidget {
  const _ChapterLink(this.title, {this.onTap});

  final String title;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final link = context.palette.link;
    final row = Container(
      constraints: const BoxConstraints(minHeight: 48),
      padding: const EdgeInsets.fromLTRB(16, 14, 8, 2),
      child: Row(
        children: [
          Expanded(
            child: Semantics(header: true, child: Text(title, style: Type.title(24))),
          ),
          if (onTap != null) ...[
            Text('Detail', style: Type.body(14, weight: 600, color: link)),
            const SizedBox(width: 4),
            AppIcon(AppIcons.forward, size: 18, stroke: 2, color: link),
          ],
        ],
      ),
    );
    return onTap == null ? row : Pressable(onTap: onTap, child: row);
  }
}

/// Title, headline number and what it means.
class _CardHead extends StatelessWidget {
  const _CardHead({
    required this.title,
    required this.value,
    required this.caption,
    this.size = 40,
  });

  final String title, value;
  final Widget caption;
  final double size;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 6,
    children: [
      SectionTitle(title),
      Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        spacing: 10,
        children: [
          Text(value, style: Type.figure(size)),
          Flexible(child: caption),
        ],
      ),
    ],
  );
}

class _TrainingCard extends StatefulWidget {
  const _TrainingCard({required this.report, required this.range});

  final TrainingReport report;
  final ReportRange range;

  @override
  State<_TrainingCard> createState() => _TrainingCardState();
}

class _TrainingCardState extends State<_TrainingCard> {
  /// The selected bar of each range, remembered separately.
  final _selected = {ReportRange.week: 6, ReportRange.fourWeeks: 3, ReportRange.year: 11};

  @override
  Widget build(BuildContext context) {
    final p = context.palette, report = widget.report;
    final selected = _selected[widget.range]!;
    final value = report.format(report.values[selected]);
    return CardBox(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 14,
        children: [
          _CardHead(
            title: 'Waktu latihan',
            value: report.total,
            size: 46,
            caption: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: '${report.delta} ',
                    style: Type.body(13, weight: 650, color: p.ink),
                  ),
                  TextSpan(text: report.deltaNote),
                ],
              ),
              style: Type.body(13, color: p.ink2),
            ),
          ),
          BarChart(
            values: report.values,
            max: report.max,
            barWidth: report.barWidth,
            goal: report.goal,
            selected: selected,
            replay: widget.range,
            onSelect: (i) => setState(() => _selected[widget.range] = i),
            label: 'Grafik waktu latihan. ${report.names[selected]}, $value',
          ),
          ColumnLabels(report.labels, gutter: BarChart.gutter, selected: selected),
          Divider(height: 1, thickness: 1, color: p.line),
          Row(
            spacing: 12,
            children: [
              Expanded(child: Text(report.names[selected], style: Type.strong)),
              Text(value, style: Type.figure(20)),
            ],
          ),
          Sub(report.note),
        ],
      ),
    );
  }
}

class _RestingHeartCard extends StatefulWidget {
  const _RestingHeartCard();

  @override
  State<_RestingHeartCard> createState() => _RestingHeartCardState();
}

class _RestingHeartCardState extends State<_RestingHeartCard> {
  static const _values = Sample.restingHeart;
  int _day = _values.length - 1;

  String get _caption {
    if (_day == _values.length - 1) return 'bpm, turun 4 dari sebulan lalu';
    final date = DateTime(2026, 11, 23 + _day);
    return 'bpm, ${date.day} ${date.month == 11 ? 'Nov' : 'Des'}';
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final small = Type.body(12, color: p.ink2);
    return CardBox(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          _CardHead(
            title: 'Detak istirahat, 30 hari',
            value: '${_values[_day]}',
            caption: Sub(_caption),
          ),
          LineChart(
            values: [for (final v in _values) v.toDouble()],
            low: 56.2,
            high: 64,
            grid: const [57, 60.1, 63.2],
            color: p.heart,
            stroke: 2,
            hairline: true,
            selected: _day,
            onSelect: (i) => setState(() => _day = i),
            label: 'Detak istirahat. ${_values[_day]} $_caption',
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            spacing: 8,
            children: [
              Text('23 Nov', style: small),
              Flexible(
                child: Text(
                  'Geser grafik untuk melihat tiap hari',
                  textAlign: TextAlign.center,
                  style: small,
                ),
              ),
              Text('22 Des', style: small),
            ],
          ),
        ],
      ),
    );
  }
}

class _SleepCard extends StatelessWidget {
  const _SleepCard();

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    const nights = Sample.nights;
    final average = nights.fold(0.0, (a, b) => a + b) / nights.length * 60;
    final long = nights.where((h) => h >= 7).length;
    return CardBox(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          _CardHead(
            title: 'Jam tidur, 7 malam',
            value: hoursMinutes((average / 5).round() * 5),
            caption: Sub('rata-rata. $long malam mencapai 7 jam'),
          ),
          NightsChart(
            bedtimes: Sample.bedtimes,
            hours: nights,
            goal: 7,
            label:
                'Jam tidur tujuh malam: '
                '${[for (final (i, h) in nights.indexed) '${Sample.weekdays[i]} ${decimal(h)} jam'].join(', ')}',
          ),
          const ColumnLabels(Sample.weekdays, gutter: NightsChart.gutter),
          Wrap(
            spacing: 16,
            runSpacing: 6,
            children: [
              LegendDot('7 jam atau lebih', color: p.sleepLong),
              LegendDot('Kurang dari 7 jam', color: p.sleepShort),
            ],
          ),
        ],
      ),
    );
  }
}

class _HabitCard extends StatefulWidget {
  const _HabitCard();

  @override
  State<_HabitCard> createState() => _HabitCardState();
}

class _HabitCardState extends State<_HabitCard> {
  static const _days = 79;
  int _day = _days - 1;

  /// 5 October to 22 December. December is real sample data, the weeks before
  /// it follow a fixed pattern that gets denser over time.
  static List<int> _minutes(List<int> december) => [
    for (var i = 0; i < _days - december.length; i++)
      switch ((i * 7919 + i * i * 31) % 97) {
        final q when q < 34 - i * .25 => 0,
        < 52 => 25,
        < 72 => 40,
        < 88 => 55,
        _ => 85,
      },
    ...december,
  ];

  static int _level(int minutes) => switch (minutes) {
    0 => 0,
    >= 80 => 5,
    >= 48 => 4,
    >= 35 => 3,
    >= 28 => 2,
    _ => 1,
  };

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final minutes = _minutes(AppScope.watch(context).december);
    final date = DateTime(2026, 10, 5 + _day);
    const names = ['Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu'];
    const months = ['Okt', 'Nov', 'Des'];
    final m = minutes[_day];
    final caption =
        '${names[date.weekday - 1]} ${date.day} ${months[date.month - 10]}: '
        '${m == 0 ? 'istirahat' : '$m menit'}';
    final small = Type.body(12, color: p.ink2);
    return CardBox(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 6,
            children: [const SectionTitle('Konsistensi, 12 minggu'), Sub(caption)],
          ),
          Padding(
            padding: const EdgeInsets.only(left: 30),
            child: Row(
              children: [
                Expanded(flex: 4, child: Text('Okt', style: small)),
                Expanded(flex: 5, child: Text('Nov', style: small)),
                Expanded(flex: 3, child: Text('Des', style: small)),
              ],
            ),
          ),
          Heatmap(
            levels: [for (final m in minutes) _level(m)],
            selected: _day,
            onSelect: (i) => setState(() => _day = i),
            label: 'Kalender latihan 12 minggu. $caption',
          ),
        ],
      ),
    );
  }
}
