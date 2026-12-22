import 'package:material_ui/material_ui.dart';

import '../charts/sleep_charts.dart';
import '../data/models.dart';
import '../data/sample_data.dart';
import '../theme/format.dart';
import '../theme/icons.dart';
import '../theme/motion.dart';
import '../theme/palette.dart';
import '../theme/type.dart';
import '../widgets/app_icon.dart';
import '../widgets/common.dart';

class SleepPage extends StatefulWidget {
  const SleepPage({super.key});

  @override
  State<SleepPage> createState() => _SleepPageState();
}

class _SleepPageState extends State<SleepPage> {
  static const _night = Sample.lastNight;
  int _selected = 1;

  /// The clock time [minutes] after falling asleep at 22.24.
  static String _clock(int minutes) {
    final t = (22 * 60 + 24 + minutes) % 1440;
    return '${(t ~/ 60).toString().padLeft(2, '0')}.${(t % 60).toString().padLeft(2, '0')}';
  }

  static int _total(SleepStage stage) =>
      _night.where((s) => s.stage == stage).fold(0, (sum, s) => sum + s.minutes);

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final start = _night.take(_selected).fold(0, (sum, s) => sum + s.minutes);
    final segment = _night[_selected];
    final name =
        '${segment.stage.label}, ${_clock(start)} sampai ${_clock(start + segment.minutes)}';
    return SubPage(
      title: 'Tidur',
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 4,
            children: [
              Text('Semalam, 22.24 sampai 05.41', style: Type.body(15, color: p.ink2)),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Text(
                      hoursMinutes(Sample.sleepMinutes),
                      style: Type.figure(72),
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    spacing: 2,
                    children: [
                      Text('82', style: Type.figure(30)),
                      const Sub('skor tidur'),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
        CardBox(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 14,
            children: [
              const SectionTitle('Tahap tidur'),
              Hypnogram(
                segments: _night,
                selected: _selected,
                onSelect: (i) => setState(() => _selected = i),
                label: 'Grafik tahap tidur. $name, ${segment.minutes} menit',
              ),
              ExcludeSemantics(
                child: Padding(
                  padding: const EdgeInsets.only(left: Hypnogram.gutter),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      for (final time in const ['22.24', '00.50', '03.15', '05.41'])
                        Text(time, style: Type.body(12, color: p.ink2)),
                    ],
                  ),
                ),
              ),
              Divider(height: 1, thickness: 1, color: p.line),
              Row(
                spacing: 12,
                children: [
                  Expanded(child: Text(name, style: Type.strong)),
                  Text('${segment.minutes} mnt', style: Type.figure(20)),
                ],
              ),
            ],
          ),
        ),
        CardBox(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SectionTitle('Porsi semalam'),
              const SizedBox(height: 10),
              const _Portions([SleepStage.deep, SleepStage.rem, SleepStage.light]),
              for (final (stage, ideal) in const [
                (SleepStage.deep, 'ideal 13 sampai 23%'),
                (SleepStage.rem, 'ideal 20 sampai 25%'),
                (SleepStage.light, 'sisanya'),
              ])
                LineRow(
                  minHeight: 46,
                  spacing: 10,
                  last: stage == SleepStage.light,
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(color: stage.color(p), shape: BoxShape.circle),
                    ),
                    Expanded(child: Text(stage.label)),
                    Expanded(flex: 2, child: Sub(ideal, align: TextAlign.right)),
                    ConstrainedBox(
                      constraints: const BoxConstraints(minWidth: 62),
                      child: Text(
                        hoursMinutes(_total(stage)),
                        textAlign: TextAlign.right,
                        style: Type.figure(20),
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
        const StatCard([
          ('53 bpm', 'detak terendah'),
          ('14,2', 'napas per menit'),
          ('97%', 'oksigen darah'),
        ]),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
          child: Row(
            spacing: 14,
            children: [
              AppIcon(AppIcons.moon, size: 24, color: p.sleep),
              const Expanded(
                child: Text(
                  'Tidur sebelum 22.30 malam ini supaya siap untuk interval hari Kamis.',
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Shares of the night in one segmented bar.
class _Portions extends StatelessWidget {
  const _Portions(this.stages);

  final List<SleepStage> stages;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return ExcludeSemantics(
      child: Play(
        ms: 700,
        builder: (context, clock, _) => Align(
          alignment: Alignment.centerLeft,
          child: FractionallySizedBox(
            widthFactor: clock.at(0, 700),
            child: SizedBox(
              height: 20,
              child: Row(
                spacing: 2,
                children: [
                  for (final stage in stages)
                    Expanded(
                      flex: _SleepPageState._total(stage),
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: stage.color(p),
                          borderRadius: stage == stages.last
                              ? const BorderRadius.horizontal(right: Radius.circular(4))
                              : null,
                        ),
                        child: const SizedBox.expand(),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
