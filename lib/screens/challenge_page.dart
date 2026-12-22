import 'package:material_ui/material_ui.dart';

import '../data/models.dart';
import '../data/sample_data.dart';
import '../state/app_state.dart';
import '../theme/format.dart';
import '../theme/palette.dart';
import '../theme/type.dart';
import '../widgets/common.dart';

class ChallengePage extends StatelessWidget {
  const ChallengePage({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.palette, state = AppScope.watch(context);
    return SubPage(
      title: 'Tantangan',
      spacing: 22,
      children: [
        CardBox(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 16,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 4,
                children: [
                  Text('Desember 100 km', style: Type.title(28)),
                  const Sub('Lari dan sepeda, berakhir 31 Desember'),
                ],
              ),
              for (final (i, rival) in state.standings.indexed)
                MergeSemantics(
                  child: Column(
                    spacing: 7,
                    children: [
                      Row(
                        spacing: 10,
                        children: [
                          SizedBox(width: 16, child: Text('${i + 1}', style: Type.figure(18))),
                          Expanded(
                            child: Text(
                              rival.name,
                              style: Type.body(15, weight: rival.me ? 700 : 400),
                            ),
                          ),
                          Text(
                            '${decimal(rival.km, digits: 1, fixed: true)} km',
                            style: Type.figure(20),
                          ),
                        ],
                      ),
                      Meter(
                        value: rival.km / Sample.challengeKm,
                        color: rival.me ? p.accent : p.bar,
                        delay: i * 70,
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SectionTitle('Target lain'),
            _GoalRow(
              'Tidur 7 jam',
              'malam',
              done: Sample.nights.where((h) => h >= 7).length,
              color: p.sleep,
            ),
            _GoalRow(
              'Latihan 45 menit',
              'hari',
              done: state.week.where((m) => m >= 45).length,
              color: p.train,
            ),
          ],
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 14,
          children: [
            SectionTitle(
              'Lencana',
              trailing: Sub(
                '${Sample.badges.where((b) => b.earned).length} dari ${Sample.badges.length}',
                align: TextAlign.right,
              ),
            ),
            for (var row = 0; row < 2; row++)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 10,
                children: [
                  for (final badge in Sample.badges.skip(row * 3).take(3))
                    Expanded(child: _BadgeView(badge)),
                ],
              ),
          ],
        ),
      ],
    );
  }
}

/// Seven pills, one for each day of the week.
class _GoalRow extends StatelessWidget {
  const _GoalRow(this.name, this.unit, {required this.done, required this.color});

  final String name, unit;
  final int done;
  final Color color;

  @override
  Widget build(BuildContext context) => LineRow(
    minHeight: 78,
    children: [
      Expanded(child: TwoLines(name, '$done dari 7 $unit')),
      Row(
        spacing: 4,
        children: [
          for (var i = 0; i < 7; i++)
            Container(
              width: 12,
              height: 20,
              decoration: BoxDecoration(
                color: i < done ? color : context.palette.fill,
                borderRadius: BorderRadius.circular(6),
              ),
            ),
        ],
      ),
    ],
  );
}

/// A badge shaped like a small track.
class _BadgeView extends StatelessWidget {
  const _BadgeView(this.badge);

  final Award badge;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final line = badge.earned ? Palette.onStrong.withValues(alpha: .35) : p.line;

    Widget ring(double inset, Widget child) => Container(
      margin: EdgeInsets.all(inset),
      decoration: BoxDecoration(
        border: Border.all(color: line, width: 1.5),
        borderRadius: BorderRadius.circular(40),
      ),
      child: child,
    );

    return Semantics(
      label: '${badge.mark}, ${badge.name}${badge.earned ? '' : ', belum didapat'}',
      excludeSemantics: true,
      child: Column(
        spacing: 8,
        children: [
          Container(
            width: 96,
            height: 68,
            decoration: BoxDecoration(
              color: badge.earned ? p.strong : p.fill,
              borderRadius: BorderRadius.circular(34),
            ),
            child: ring(
              6,
              ring(
                5,
                Center(
                  child: Text(
                    badge.mark,
                    textScaler: TextScaler.noScaling,
                    style: Type.figure(
                      26,
                      weight: FontWeight.w700,
                      color: badge.earned ? Palette.onStrong : p.ink2,
                    ),
                  ),
                ),
              ),
            ),
          ),
          Text(
            badge.name,
            textAlign: TextAlign.center,
            style: Type.body(13, height: 1.3, color: badge.earned ? p.ink : p.ink2),
          ),
        ],
      ),
    );
  }
}
