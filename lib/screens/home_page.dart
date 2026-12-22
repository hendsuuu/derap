import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../charts/line_chart.dart';
import '../charts/sleep_charts.dart';
import '../charts/track.dart';
import '../data/models.dart';
import '../data/sample_data.dart';
import '../state/app_state.dart';
import '../theme/format.dart';
import '../theme/icons.dart';
import '../theme/motion.dart';
import '../theme/palette.dart';
import '../theme/type.dart';
import '../widgets/app_icon.dart';
import '../widgets/common.dart';
import '../widgets/pressable.dart';
import 'activity_page.dart';
import 'challenge_page.dart';
import 'food_page.dart';
import 'heart_page.dart';
import 'program_page.dart';
import 'session_page.dart';
import 'shell.dart';
import 'sleep_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key, required this.onShowTab});

  final ValueChanged<AppTab> onShowTab;

  @override
  Widget build(BuildContext context) {
    final p = context.palette, state = AppScope.watch(context);
    final latest = state.activities;
    return ListView(
      padding: EdgeInsets.zero,
      children: [
        _Hero(onProfile: () => onShowTab(AppTab.profile)),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 22, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 24,
            children: [
              Rise(child: _Streak(onHistory: () => onShowTab(AppTab.activity))),
              const Rise(delay: 60, child: _UpNext()),
              const Rise(delay: 120, child: _Vitals()),
              Rise(
                child: CardBox(
                  onTap: () => context.open(const ChallengePage()),
                  child: Column(
                    spacing: 12,
                    children: [
                      Row(
                        spacing: 12,
                        children: [
                          Expanded(
                            child: TwoLines(
                              'Desember 100 km',
                              '9 hari lagi. Kamu peringkat ${state.rank} dari 4',
                              weight: 650,
                            ),
                          ),
                          Text(
                            '${decimal(state.decemberKm, digits: 1)} km',
                            style: Type.figure(24),
                          ),
                        ],
                      ),
                      Meter(
                        value: state.decemberKm / Sample.challengeKm,
                        color: p.accent,
                        height: 10,
                      ),
                    ],
                  ),
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SectionTitle('Terakhir'),
                  _Recent(latest[0]),
                  _Recent(latest[1], last: true),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Hero extends StatefulWidget {
  const _Hero({required this.onProfile});

  final VoidCallback onProfile;

  @override
  State<_Hero> createState() => _HeroState();
}

class _HeroState extends State<_Hero> {
  int _lane = 0;

  @override
  Widget build(BuildContext context) {
    final p = context.palette, state = AppScope.watch(context);
    final lanes = [
      (
        name: 'Gerak',
        value: thousands(Sample.steps),
        goal: 'dari ${thousands(state.stepTarget)} langkah',
        progress: state.stepProgress,
      ),
      (
        name: 'Latihan',
        value: '${state.todayMinutes}',
        goal: 'dari ${state.minuteTarget} menit',
        progress: state.minuteProgress,
      ),
      (
        name: 'Tidur',
        value: hoursMinutes(Sample.sleepMinutes),
        goal: 'dari ${decimal(state.sleepTarget)} jam',
        progress: state.sleepProgress,
      ),
    ];
    return Container(
      padding: EdgeInsets.fromLTRB(20, topInset(context) + 8, 20, 20),
      decoration: BoxDecoration(
        color: p.hero,
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(28)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 18,
        children: [
          Row(
            spacing: 8,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 2,
                  children: [
                    Text('Selasa, 22 Desember', style: Type.body(14, color: p.ink2)),
                    Semantics(
                      header: true,
                      child: Text('Sore, Raka', style: Type.title(30)),
                    ),
                  ],
                ),
              ),
              Stack(
                children: [
                  RoundButton(
                    icon: AppIcons.bell,
                    iconSize: 23,
                    stroke: 1.75,
                    label: 'Notifikasi, 2 baru',
                    onTap: () => context.notInSample('Notifikasi'),
                  ),
                  Positioned(
                    top: 9,
                    right: 10,
                    child: IgnorePointer(
                      child: Container(
                        width: 9,
                        height: 9,
                        decoration: BoxDecoration(color: p.accent, shape: BoxShape.circle),
                      ),
                    ),
                  ),
                ],
              ),
              Pressable(
                onTap: widget.onProfile,
                label: 'Profil Raka',
                radius: 22,
                child: Container(
                  width: 44,
                  height: 44,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: p.avatar, shape: BoxShape.circle),
                  child: Text(
                    Sample.initials,
                    textScaler: TextScaler.noScaling,
                    style: Type.figure(18, color: Palette.onStrong),
                  ),
                ),
              ),
            ],
          ),
          Semantics(
            label:
                'Lintasan harian. '
                '${[for (final l in lanes) '${l.name} ${(l.progress * 100).round()} persen'].join(', ')}',
            excludeSemantics: true,
            child: DailyTrack(
              progress: [for (final lane in lanes) lane.progress],
              colors: p.lanes,
              numberColors: p.laneNumbers,
              bed: p.laneBed,
              finish: p.ink,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: Column(
                  key: ValueKey(_lane),
                  mainAxisSize: MainAxisSize.min,
                  spacing: 3,
                  children: [
                    Text(
                      lanes[_lane].value,
                      textScaler: TextScaler.noScaling,
                      style: Type.figure(52),
                    ),
                    Text(
                      lanes[_lane].goal,
                      textScaler: TextScaler.noScaling,
                      style: Type.body(13, color: p.ink2),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Row(
            spacing: 8,
            children: [
              for (final (i, lane) in lanes.indexed)
                Expanded(
                  child: Pressable(
                    onTap: () => setState(() => _lane = i),
                    selected: i == _lane,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      decoration: BoxDecoration(
                        color: p.laneSelected.withValues(alpha: i == _lane ? 1 : 0),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 5,
                        children: [
                          Row(
                            spacing: 7,
                            children: [
                              Container(
                                width: 18,
                                height: 18,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: p.lanes[i],
                                  shape: BoxShape.circle,
                                ),
                                child: Text(
                                  '${i + 1}',
                                  textScaler: TextScaler.noScaling,
                                  style: Type.figure(13, color: p.laneNumbers[i]),
                                ),
                              ),
                              Flexible(
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(lane.name, style: Type.body(13, color: p.ink2)),
                                ),
                              ),
                            ],
                          ),
                          Text(
                            '${(lane.progress * 100).round()}%',
                            style: Type.figure(22),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Streak extends StatelessWidget {
  const _Streak({required this.onHistory});

  final VoidCallback onHistory;

  @override
  Widget build(BuildContext context) {
    final p = context.palette, state = AppScope.watch(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        Row(
          children: [
            const Expanded(child: SectionTitle('${Sample.streakDays} hari beruntun')),
            Pressable(
              onTap: onHistory,
              child: Container(
                constraints: const BoxConstraints(minHeight: 44, minWidth: 44),
                alignment: Alignment.centerRight,
                child: Text('Riwayat', style: Type.body(14, weight: 600, color: p.link)),
              ),
            ),
          ],
        ),
        LayoutBuilder(
          builder: (context, box) => Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (final (i, minutes) in state.week.indexed)
                Semantics(
                  label: '${Sample.weekdays[i]}, $minutes dari ${state.minuteTarget} menit',
                  excludeSemantics: true,
                  child: Column(
                    spacing: 6,
                    children: [
                      MiniLap(
                        progress: (minutes / state.minuteTarget).clamp(0, 1),
                        color: i == 6 ? p.accent : p.graph,
                        bed: p.line,
                        delay: 200 + i * 50,
                        width: math.min(42, (box.maxWidth - 6 * 6) / 7),
                      ),
                      Text(
                        Sample.weekdays[i],
                        style: Type.body(
                          12,
                          weight: i == 6 ? 700 : 400,
                          color: i == 6 ? p.ink : p.ink2,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _UpNext extends StatelessWidget {
  const _UpNext();

  @override
  Widget build(BuildContext context) => CardBox(
    child: Row(
      spacing: 14,
      children: [
        Expanded(
          child: Pressable(
            onTap: () => context.open(const ProgramPage()),
            radius: 8,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 4,
              children: [
                const Sub('Berikutnya, 17.30'),
                Text('Lari tempo 6 km', style: Type.title(24)),
                const Sub('Sekitar 34 menit. Program 10K, minggu 5 dari 8'),
              ],
            ),
          ),
        ),
        StartButton(
          label: 'Mulai lari tempo',
          onTap: () => context.open(const SessionPage.tempoRun()),
        ),
      ],
    ),
  );
}

/// Heart, sleep, water and food, two by two.
class _Vitals extends StatelessWidget {
  const _Vitals();

  @override
  Widget build(BuildContext context) {
    final p = context.palette, state = AppScope.watch(context);
    final eaten = Sample.meals.fold(0, (sum, m) => sum + m.kcal);
    return Column(
      spacing: 12,
      children: [
        _Pair(
          _VitalCard(
            name: 'Jantung',
            icon: AppIcons.heart,
            color: p.heart,
            value: '${Sample.restingHeart.last}',
            unit: 'bpm istirahat',
            onTap: () => context.open(const HeartPage()),
            chart: Sparkline(
              values: const [62, 61.2, 61.7, 60.2, 60.5, 59, 58.2],
              color: p.heart,
            ),
          ),
          _VitalCard(
            name: 'Tidur',
            icon: AppIcons.moon,
            color: p.sleep,
            value: hoursMinutes(Sample.sleepMinutes),
            detail: '22.24 sampai 05.41',
            onTap: () => context.open(const SleepPage()),
            chart: const SleepStrip(segments: Sample.lastNight),
          ),
        ),
        _Pair(
          _VitalCard(
            name: 'Air',
            icon: AppIcons.water,
            color: p.water,
            value: decimal(state.cups * AppState.cupLitres),
            unit: 'dari 2,5 L',
            onTap: () => context.open(const FoodPage()),
            action: Pressable(
              onTap: state.addCup,
              label: 'Tambah 250 mililiter',
              radius: 22,
              child: SizedBox.square(
                dimension: 44,
                child: Center(
                  child: Container(
                    width: 32,
                    height: 32,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(color: p.waterButton, shape: BoxShape.circle),
                    child: const AppIcon(
                      AppIcons.plus,
                      size: 18,
                      stroke: 2.4,
                      color: Palette.onStrong,
                    ),
                  ),
                ),
              ),
            ),
            chart: Row(
              spacing: 3,
              children: [
                for (var i = 0; i < AppState.maxCups; i++)
                  Expanded(
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      height: 26,
                      decoration: BoxDecoration(
                        color: i < state.cups ? p.water : p.fill,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          _VitalCard(
            name: 'Makan',
            icon: AppIcons.meal,
            color: p.food,
            value: thousands(eaten),
            unit: 'kkal',
            detail: 'Sisa ${thousands(Sample.kcalTarget - eaten)} kkal',
            onTap: () => context.open(const FoodPage()),
            chart: Meter(value: eaten / Sample.kcalTarget, color: p.food, height: 10),
          ),
        ),
      ],
    );
  }
}

/// Two cards of equal height.
class _Pair extends StatelessWidget {
  const _Pair(this.left, this.right);

  final Widget left, right;

  @override
  Widget build(BuildContext context) => IntrinsicHeight(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        Expanded(child: left),
        Expanded(child: right),
      ],
    ),
  );
}

class _VitalCard extends StatelessWidget {
  const _VitalCard({
    required this.name,
    required this.icon,
    required this.color,
    required this.value,
    required this.chart,
    required this.onTap,
    this.unit,
    this.detail,
    this.action,
  });

  final String name;
  final IconShape icon;
  final Color color;
  final String value;
  final String? unit, detail;
  final Widget chart;
  final VoidCallback onTap;

  /// Sits over the top right corner, outside the card's own tap area.
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final card = CardBox(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 132),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          spacing: 10,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 4,
              children: [
                Row(
                  spacing: 8,
                  children: [
                    AppIcon(icon, size: 18, stroke: 2, color: color),
                    Text(name, style: Type.body(14, weight: 600)),
                  ],
                ),
                const SizedBox(height: 2),
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.end,
                  spacing: 5,
                  children: [
                    Text(value, style: Type.figure(34)),
                    if (unit != null) Sub(unit!),
                  ],
                ),
                if (detail != null) Sub(detail!),
              ],
            ),
            chart,
          ],
        ),
      ),
    );
    if (action == null) return card;
    return Stack(
      fit: StackFit.passthrough,
      children: [
        card,
        Positioned(top: 6, right: 6, child: action!),
      ],
    );
  }
}

class _Recent extends StatelessWidget {
  const _Recent(this.activity, {this.last = false});

  final Activity activity;
  final bool last;

  @override
  Widget build(BuildContext context) => LineRow(
    minHeight: 68,
    last: last,
    onTap: () => context.open(ActivityPage(activity)),
    children: [
      AppIcon(activity.sport.icon, size: 26, color: context.palette.icon),
      Expanded(child: TwoLines(activity.title, activity.when)),
      Text(activity.primary, style: Type.figure(22)),
    ],
  );
}
