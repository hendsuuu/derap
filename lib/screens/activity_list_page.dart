import 'package:material_ui/material_ui.dart';

import '../data/models.dart';
import '../state/app_state.dart';
import '../theme/format.dart';
import '../theme/palette.dart';
import '../theme/type.dart';
import '../widgets/app_icon.dart';
import '../widgets/common.dart';
import '../widgets/pressable.dart';
import 'activity_page.dart';

/// The month at a glance, then every session.
class ActivityListPage extends StatefulWidget {
  const ActivityListPage({super.key});

  @override
  State<ActivityListPage> createState() => _ActivityListPageState();
}

class _ActivityListPageState extends State<ActivityListPage> {
  /// Null shows every sport.
  Sport? _filter;

  static const _filters = [
    null,
    Sport.run,
    Sport.gym,
    Sport.badminton,
    Sport.swim,
    Sport.bike,
    Sport.yoga,
  ];

  @override
  Widget build(BuildContext context) {
    final p = context.palette, state = AppScope.watch(context);
    final total = state.december.fold(0, (a, b) => a + b);
    final shown = [
      for (final a in state.activities)
        if (_filter == null || a.sport == _filter) a,
    ];
    return ListView(
      padding: EdgeInsets.only(top: topInset(context) + 8, bottom: 24),
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 4,
            children: [
              Semantics(header: true, child: Text('Aktivitas', style: Type.title(34))),
              Text(
                'Desember: ${state.decemberSessions} sesi, ${hoursMinutes(total)}, '
                '${decimal(state.decemberKm, digits: 1)} km',
                style: Type.body(15, color: p.ink2),
              ),
              const SizedBox(height: 14),
              _MonthCard(minutes: state.december),
            ],
          ),
        ),
        const SizedBox(height: 22),
        SizedBox(
          height: 44,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: _filters.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (_, i) {
              final sport = _filters[i], on = sport == _filter;
              return Pressable(
                onTap: () => setState(() => _filter = sport),
                selected: on,
                radius: 22,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: on ? p.ink : p.card,
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: Text(
                    sport?.label ?? 'Semua',
                    style: Type.body(14, weight: 600, color: on ? p.bg : p.ink),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 14),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: shown.isEmpty
              ? _Empty(_filter!)
              : Column(
                  children: [
                    for (final a in shown) _ActivityRow(a, last: a == shown.last),
                  ],
                ),
        ),
      ],
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty(this.sport);

  final Sport sport;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 40),
    child: Column(
      spacing: 10,
      children: [
        AppIcon(sport.icon, size: 32, color: context.palette.ink2),
        Text('Belum ada ${sport.label.toLowerCase()} bulan ini', style: Type.strong),
        const Sub('Tekan tombol merah di bawah untuk mulai sesi.', align: TextAlign.center),
      ],
    ),
  );
}

class _ActivityRow extends StatelessWidget {
  const _ActivityRow(this.activity, {required this.last});

  final Activity activity;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return LineRow(
      minHeight: 74,
      last: last,
      onTap: () => context.open(ActivityPage(activity)),
      children: [
        Container(
          width: 46,
          height: 46,
          alignment: Alignment.center,
          decoration: BoxDecoration(color: p.card, borderRadius: BorderRadius.circular(14)),
          child: AppIcon(activity.sport.icon, size: 25, color: p.icon),
        ),
        Expanded(child: TwoLines(activity.title, activity.when)),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisSize: MainAxisSize.min,
          spacing: 3,
          children: [
            Text(activity.primary, style: Type.figure(22)),
            Sub(activity.secondary),
          ],
        ),
      ],
    );
  }
}

/// December as a calendar, shaded by training time.
class _MonthCard extends StatelessWidget {
  const _MonthCard({required this.minutes});

  final List<int> minutes;

  /// Index into the heat scale, or null for a rest day.
  static int? _level(int minutes) => switch (minutes) {
    0 => null,
    >= 80 => 4,
    >= 48 => 3,
    >= 35 => 1,
    _ => 0,
  };

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final small = Type.body(12, color: p.ink2);

    Widget day(int n) {
      if (n < 1 || n > 31) return const SizedBox(height: 38);
      final m = n <= minutes.length ? minutes[n - 1] : 0;
      final level = _level(m);
      return Semantics(
        label: m > 0 ? '$n Desember, $m menit' : '$n Desember',
        excludeSemantics: true,
        child: Container(
          height: 38,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: level == null ? null : p.heat[level],
            borderRadius: BorderRadius.circular(10),
          ),
          foregroundDecoration: n == minutes.length
              ? BoxDecoration(
                  border: Border.all(color: p.accent, width: 2.5),
                  borderRadius: BorderRadius.circular(10),
                )
              : null,
          child: Text(
            '$n',
            style: Type.figure(
              16,
              color: switch (level) {
                null => p.ink2,
                >= 3 => p.onHeatHigh,
                _ => p.onHeatLow,
              },
            ),
          ),
        ),
      );
    }

    return CardBox(
      child: Column(
        spacing: 10,
        children: [
          ExcludeSemantics(
            child: Row(
              children: [
                for (final name in const ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'])
                  Expanded(
                    child: Text(name, textAlign: TextAlign.center, style: small),
                  ),
              ],
            ),
          ),
          Column(
            spacing: 4,
            children: [
              // 1 December 2026 is a Tuesday.
              for (var week = 0; week < 5; week++)
                Row(
                  spacing: 4,
                  children: [
                    for (var i = 0; i < 7; i++) Expanded(child: day(week * 7 + i)),
                  ],
                ),
            ],
          ),
          ExcludeSemantics(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              spacing: 6,
              children: [
                Text('Ringan', style: small),
                for (final level in const [0, 1, 3, 4])
                  Container(
                    width: 14,
                    height: 14,
                    decoration: BoxDecoration(
                      color: p.heat[level],
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                Text('Berat', style: small),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
