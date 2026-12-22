import 'package:material_ui/material_ui.dart';

import '../charts/line_chart.dart';
import '../data/sample_data.dart';
import '../theme/format.dart';
import '../theme/palette.dart';
import '../theme/type.dart';
import '../widgets/common.dart';

class BodyPage extends StatefulWidget {
  const BodyPage({super.key});

  @override
  State<BodyPage> createState() => _BodyPageState();
}

class _BodyPageState extends State<BodyPage> {
  static const _weights = Sample.weights;
  int _week = _weights.length - 1;

  String get _date {
    if (_week == _weights.length - 1) return 'Hari ini, 06.05';
    final date = DateTime(2026, 10, 6 + 7 * _week);
    return 'Selasa ${date.day} ${const ['Oktober', 'November', 'Desember'][date.month - 10]}';
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final weight = decimal(_weights[_week], digits: 1, fixed: true);
    final lost = _weights.first - _weights.last;
    final toLose = _weights.first - Sample.weightTarget;
    return SubPage(
      title: 'Berat badan',
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 4,
            children: [
              Text(_date, style: Type.body(15, color: p.ink2)),
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                spacing: 8,
                children: [
                  Text(weight, style: Type.figure(72)),
                  Text('kg', style: Type.body(15, color: p.ink2)),
                ],
              ),
            ],
          ),
        ),
        CardBox(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              const SectionTitle('12 minggu', trailing: Sub('target 69 kg')),
              LineChart(
                values: _weights,
                low: 68,
                high: 75,
                height: 190,
                grid: const [74, 72, 70],
                goal: Sample.weightTarget,
                hairline: true,
                color: p.graph,
                markerColor: p.accent,
                selected: _week,
                onSelect: (i) => setState(() => _week = i),
                label: 'Berat badan 12 minggu. $_date, $weight kilogram',
              ),
              ExcludeSemantics(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    for (final date in const ['6 Okt', '10 Nov', '22 Des'])
                      Text(date, style: Type.body(12, color: p.ink2)),
                  ],
                ),
              ),
            ],
          ),
        ),
        CardBox(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              SectionTitle(
                'Menuju 69 kg',
                trailing: Sub(
                  '${decimal(lost, digits: 1)} dari ${decimal(toLose, digits: 1)} kg',
                  align: TextAlign.right,
                ),
              ),
              Meter(value: lost / toLose, color: p.graph),
              const Sub('Dengan laju sekarang, tercapai sekitar awal Maret.'),
            ],
          ),
        ),
        const StatCard([
          ('23,6', 'BMI, normal'),
          ('18,6%', 'lemak tubuh'),
          ('33,9 kg', 'massa otot'),
        ]),
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: PrimaryButton(
            'Catat berat hari ini',
            onTap: () => context.notInSample('Catat berat'),
          ),
        ),
      ],
    );
  }
}
