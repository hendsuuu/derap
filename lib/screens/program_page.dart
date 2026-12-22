import 'package:material_ui/material_ui.dart';

import '../charts/column_charts.dart';
import '../data/sample_data.dart';
import '../theme/icons.dart';
import '../theme/motion.dart';
import '../theme/palette.dart';
import '../theme/type.dart';
import '../widgets/app_icon.dart';
import '../widgets/common.dart';
import 'session_page.dart';

class ProgramPage extends StatefulWidget {
  const ProgramPage({super.key});

  @override
  State<ProgramPage> createState() => _ProgramPageState();
}

class _ProgramPageState extends State<ProgramPage> {
  int _week = 4;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final planned = Sample.planKm[_week], done = Sample.doneKm[_week];
    final caption = 'Minggu ${_week + 1}: ${done > 0 ? '$done dari ' : 'rencana '}$planned km';
    return SubPage(
      title: 'Program',
      spacing: 18,
      children: [
        const _ProgramCard(),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SectionTitle('Minggu ini'),
            for (final day in Sample.planWeek)
              LineRow(
                minHeight: 74,
                last: day == Sample.planWeek.last,
                children: [
                  ConstrainedBox(
                    constraints: const BoxConstraints(minWidth: 38),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      spacing: 1,
                      children: [
                        Sub(day.day),
                        Text(day.date, style: Type.figure(22)),
                      ],
                    ),
                  ),
                  Expanded(child: TwoLines(day.name, day.detail)),
                  if (day.done)
                    Semantics(
                      label: 'Selesai',
                      child: Container(
                        width: 32,
                        height: 32,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(color: p.strong, shape: BoxShape.circle),
                        child: const AppIcon(
                          AppIcons.check,
                          size: 18,
                          stroke: 2.6,
                          color: Palette.onStrong,
                        ),
                      ),
                    ),
                  if (day.today)
                    StartButton(
                      label: 'Mulai lari tempo',
                      height: 44,
                      onTap: () => context.open(const SessionPage.tempoRun()),
                    ),
                ],
              ),
          ],
        ),
        CardBox(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 14,
            children: [
              SectionTitle(
                'Jarak per minggu',
                trailing: Sub(caption, align: TextAlign.right),
              ),
              PlanChart(
                planned: Sample.planKm,
                done: Sample.doneKm,
                onSelect: (i) => setState(() => _week = i),
                label: 'Jarak lari per minggu. $caption',
              ),
              ColumnLabels(
                [for (var i = 1; i <= Sample.planKm.length; i++) '$i'],
                selected: _week,
              ),
              Wrap(
                spacing: 16,
                runSpacing: 6,
                children: [
                  LegendDot('Sudah lari', color: p.graph, square: true),
                  LegendDot('Rencana', color: p.fill, square: true, outline: p.ink2),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ProgramCard extends StatelessWidget {
  const _ProgramCard();

  @override
  Widget build(BuildContext context) {
    final quiet = Type.body(14, color: Palette.onSession2);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: context.palette.strong,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('10K di bawah 55 menit', style: Type.title(32, color: Palette.onStrong)),
          const SizedBox(height: 6),
          Text('Lomba Minggu, 17 Januari. 26 hari lagi', style: quiet),
          const SizedBox(height: 18),
          ExcludeSemantics(
            child: Play(
              ms: 1200,
              builder: (context, clock, _) => Row(
                spacing: 4,
                children: [
                  for (var week = 0; week < 8; week++)
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(3),
                        child: LinearProgressIndicator(
                          minHeight: 12,
                          value:
                              switch (week) {
                                < 4 => 1.0,
                                4 => .2,
                                _ => 0.0,
                              } *
                              clock.at(week * 70, 700),
                          color: Palette.lap,
                          backgroundColor: Palette.onStrong.withValues(alpha: .16),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text('Minggu 5 dari 8', style: quiet),
        ],
      ),
    );
  }
}
