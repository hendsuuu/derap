import 'package:material_ui/material_ui.dart';

import '../data/models.dart';
import '../state/app_state.dart';
import '../theme/format.dart';
import '../theme/icons.dart';
import '../theme/motion.dart';
import '../theme/palette.dart';
import '../theme/type.dart';
import '../widgets/app_icon.dart';
import '../widgets/common.dart';
import '../widgets/pressable.dart';
import 'shell.dart';

/// Goal, sports, daily targets.
class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  int _step = 0;
  int _goal = 0;
  final Set<Sport> _sports = {Sport.run, Sport.badminton, Sport.gym};

  void _next() {
    if (_step < 2) return setState(() => _step++);
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => const Shell()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return PopScope(
      canPop: _step == 0,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) setState(() => _step--);
      },
      child: StatusBar(
        child: Scaffold(
          body: Column(
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(24, topInset(context) + 12, 24, 0),
                child: Semantics(
                  label: 'Langkah ${_step + 1} dari 3',
                  child: Row(
                    spacing: 6,
                    children: [
                      for (var i = 0; i < 3; i++)
                        Expanded(
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            height: 6,
                            decoration: BoxDecoration(
                              color: i <= _step ? p.strong : p.line,
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 260),
                  switchInCurve: kEase,
                  child: ListView(
                    key: ValueKey(_step),
                    padding: const EdgeInsets.fromLTRB(24, 28, 24, 16),
                    children: switch (_step) {
                      0 => _goalStep(),
                      1 => _sportStep(),
                      _ => _targetStep(context),
                    },
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(24, 8, 24, 28 + bottomInset(context)),
                child: PrimaryButton(_step < 2 ? 'Lanjut' : 'Buka beranda', onTap: _next),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _goalStep() => [
    const _Heading(
      'Apa yang mau kamu kejar?',
      'Jawabanmu menentukan program dan target harian. Bisa diganti kapan saja.',
    ),
    for (final (i, (title, detail)) in const [
      ('Lari lebih jauh', 'Program bertahap sampai 10K'),
      ('Turunkan berat badan', 'Defisit kalori yang wajar'),
      ('Tidur lebih teratur', 'Jam tidur dan bangun konsisten'),
      ('Tetap aktif', 'Cukup bergerak tiap hari'),
    ].indexed)
      Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: _GoalOption(
          title: title,
          detail: detail,
          selected: i == _goal,
          onTap: () => setState(() => _goal = i),
        ),
      ),
  ];

  List<Widget> _sportStep() {
    const order = [
      [Sport.run, Sport.badminton],
      [Sport.gym, Sport.bike],
      [Sport.swim, Sport.yoga],
    ];
    return [
      const _Heading('Olahraga apa yang biasa kamu lakukan?', 'Pilih satu atau lebih.'),
      for (final pair in order)
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Row(
            spacing: 10,
            children: [
              for (final sport in pair)
                Expanded(
                  child: SportTile(
                    sport: sport,
                    selected: _sports.contains(sport),
                    onTap: () => setState(() {
                      if (!_sports.remove(sport)) _sports.add(sport);
                    }),
                  ),
                ),
            ],
          ),
        ),
    ];
  }

  List<Widget> _targetStep(BuildContext context) {
    final p = context.palette, state = AppScope.watch(context);
    return [
      const _Heading(
        'Target harianmu',
        'Tiga jalur ini yang kamu lihat di beranda setiap hari.',
      ),
      _TargetRow(
        name: 'Gerak',
        value: thousands(state.stepTarget),
        unit: 'langkah',
        color: p.move,
        onChange: (by) => state.changeStepTarget(by * 500),
      ),
      _TargetRow(
        name: 'Latihan',
        value: '${state.minuteTarget}',
        unit: 'menit',
        color: p.train,
        onChange: (by) => state.changeMinuteTarget(by * 5),
      ),
      _TargetRow(
        name: 'Tidur',
        value: decimal(state.sleepTarget),
        unit: 'jam',
        color: p.sleep,
        onChange: (by) => state.changeSleepTarget(by * .5),
      ),
    ];
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.title, this.detail);

  final String title, detail;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 20),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        Semantics(header: true, child: Text(title, style: Type.title(38))),
        Text(detail, style: Type.body(15, color: context.palette.ink2)),
      ],
    ),
  );
}

class _GoalOption extends StatelessWidget {
  const _GoalOption({
    required this.title,
    required this.detail,
    required this.selected,
    required this.onTap,
  });

  final String title, detail;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Pressable(
      onTap: onTap,
      selected: selected,
      radius: 18,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        constraints: const BoxConstraints(minHeight: 76),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: p.card,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: selected ? p.ink : p.line, width: selected ? 2 : 1),
        ),
        child: Row(
          spacing: 14,
          children: [
            Expanded(child: TwoLines(title, detail, weight: 650)),
            Container(
              width: 26,
              height: 26,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: selected ? p.strong : p.fill,
                shape: BoxShape.circle,
              ),
              child: selected
                  ? const AppIcon(AppIcons.check, size: 16, stroke: 3, color: Palette.onStrong)
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}

/// A sport that can be switched on. Also used when starting a session.
class SportTile extends StatelessWidget {
  const SportTile({
    super.key,
    required this.sport,
    required this.selected,
    required this.onTap,
    this.height = 104,
  });

  final Sport sport;
  final bool selected;
  final VoidCallback onTap;
  final double height;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final ink = selected ? Palette.onStrong : p.ink;
    return Pressable(
      onTap: onTap,
      selected: selected,
      radius: 18,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        height: height,
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: selected ? p.strong : p.card,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            AppIcon(sport.icon, size: 28, color: ink),
            Text(sport.label, maxLines: 1, style: Type.body(14, weight: 650, color: ink)),
          ],
        ),
      ),
    );
  }
}

class _TargetRow extends StatelessWidget {
  const _TargetRow({
    required this.name,
    required this.value,
    required this.unit,
    required this.color,
    required this.onChange,
  });

  final String name, value, unit;
  final Color color;

  /// Called with 1 or -1.
  final ValueChanged<int> onChange;

  @override
  Widget build(BuildContext context) {
    final fill = context.palette.fill;
    Widget step(IconShape icon, String verb, int by) => RoundButton(
      icon: icon,
      label: '$verb target $name',
      size: 48,
      iconSize: 20,
      background: fill,
      onTap: () => onChange(by),
    );
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 18),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: context.palette.line)),
      ),
      child: Row(
        spacing: 12,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 4,
              children: [
                Row(
                  spacing: 8,
                  children: [
                    LaneDot(color),
                    Text(name, style: Type.body(15, weight: 650)),
                  ],
                ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  spacing: 6,
                  children: [
                    Text(value, style: Type.figure(36)),
                    Sub(unit),
                  ],
                ),
              ],
            ),
          ),
          step(AppIcons.minus, 'Kurangi', -1),
          step(AppIcons.plus, 'Tambah', 1),
        ],
      ),
    );
  }
}

/// The colour of a lane, next to its name.
class LaneDot extends StatelessWidget {
  const LaneDot(this.color, {super.key});

  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    width: 12,
    height: 12,
    decoration: BoxDecoration(color: color, shape: BoxShape.circle),
  );
}
