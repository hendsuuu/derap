import 'package:material_ui/material_ui.dart';

import '../charts/column_charts.dart';
import '../data/sample_data.dart';
import '../theme/motion.dart';
import '../theme/palette.dart';
import '../theme/type.dart';
import '../widgets/common.dart';

class HeartPage extends StatefulWidget {
  const HeartPage({super.key});

  @override
  State<HeartPage> createState() => _HeartPageState();
}

class _HeartPageState extends State<HeartPage> {
  static const _hours = Sample.heartHours;
  int _hour = _hours.length - 1;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final (low, high) = _hours[_hour];
    final caption = '${_hour.toString().padLeft(2, '0')}.00: $low sampai $high bpm';
    return SubPage(
      title: 'Jantung',
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 4,
            children: [
              Text('Sekarang, 15.42', style: Type.body(15, color: p.ink2)),
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                spacing: 8,
                children: [
                  Text('${Sample.heartNow}', style: Type.figure(72)),
                  Text('bpm, santai', style: Type.body(15, color: p.ink2)),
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
              SectionTitle(
                'Rentang hari ini',
                trailing: Sub(caption, align: TextAlign.right),
              ),
              RangeChart(
                ranges: _hours,
                low: 40,
                high: 160,
                grid: const [40, 80, 120, 160],
                color: p.heart,
                selected: _hour,
                onSelect: (i) => setState(() => _hour = i),
                label: 'Rentang detak jantung per jam. $caption',
              ),
              ExcludeSemantics(
                child: Padding(
                  padding: const EdgeInsets.only(left: RangeChart.gutter),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      for (final time in const ['00.00', '05.00', '10.00', '15.00'])
                        Text(time, style: Type.body(12, color: p.ink2)),
                    ],
                  ),
                ),
              ),
              const Sub('Puncak 148 bpm pukul 06.00, saat gym badan atas.'),
            ],
          ),
        ),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              for (final (name, value, detail) in const [
                ('Istirahat', '58 bpm', 'Turun 4 dalam sebulan'),
                ('Variabilitas (HRV)', '54 md', 'Normalmu 46 sampai 60'),
              ])
                Expanded(
                  child: CardBox(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 6,
                      children: [
                        Text(name, style: Type.body(14, weight: 600)),
                        Text(value, style: Type.figure(36)),
                        Sub(detail),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
        CardBox(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 14,
            children: [
              const SectionTitle('VO2 maks'),
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                spacing: 8,
                children: [
                  Text('46', style: Type.figure(40)),
                  const Flexible(child: Sub('bagus untuk usia 20 sampai 29')),
                ],
              ),
              const _FitnessScale(),
            ],
          ),
        ),
      ],
    );
  }
}

/// Where the user's VO2 max sits between low and superior.
class _FitnessScale extends StatelessWidget {
  const _FitnessScale();

  static const _bands = [('Rendah', 10), ('Cukup', 6), ('Bagus', 8), ('Unggul', 8)];
  static const _position = .625;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final colors = [p.heat[0], p.heat[1], p.heat[2], p.heat[4]];
    return Semantics(
      label: 'Berada di rentang bagus',
      excludeSemantics: true,
      child: Column(
        spacing: 6,
        children: [
          SizedBox(
            height: 26,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Row(
                  spacing: 3,
                  children: [
                    for (final (i, (_, share)) in _bands.indexed)
                      Expanded(
                        flex: share,
                        child: Container(
                          height: 12,
                          decoration: BoxDecoration(
                            color: colors[i],
                            borderRadius: BorderRadius.horizontal(
                              left: Radius.circular(i == 0 ? 4 : 0),
                              right: Radius.circular(i == 3 ? 4 : 0),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                Align(
                  alignment: const Alignment(_position * 2 - 1, 0),
                  child: Rise(
                    child: Container(
                      width: 12,
                      height: 26,
                      decoration: BoxDecoration(
                        color: p.accent,
                        border: Border.symmetric(
                          vertical: BorderSide(color: p.card, width: 3),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Row(
            spacing: 3,
            children: [
              for (final (name, share) in _bands)
                Expanded(
                  flex: share,
                  child: Text(
                    name,
                    maxLines: 1,
                    softWrap: false,
                    overflow: TextOverflow.visible,
                    style: Type.body(12, color: p.ink2),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
