import 'package:material_ui/material_ui.dart';

import '../data/models.dart';
import '../theme/icons.dart';
import '../theme/palette.dart';
import '../theme/type.dart';
import '../widgets/app_icon.dart';
import '../widgets/common.dart';
import 'onboarding_page.dart';
import 'session_page.dart';

/// Choose a sport and how far or how long to go.
class StartPage extends StatefulWidget {
  const StartPage({super.key});

  @override
  State<StartPage> createState() => _StartPageState();
}

class _StartPageState extends State<StartPage> {
  Sport _sport = Sport.run;
  GoalKind _kind = GoalKind.distance;
  int _km = 6, _minutes = 30;

  List<GoalKind> get _kinds => [
    if (_sport.hasDistance) GoalKind.distance,
    GoalKind.time,
    GoalKind.open,
  ];

  void _pick(Sport sport) => setState(() {
    _sport = sport;
    if (!_kinds.contains(_kind)) _kind = GoalKind.time;
  });

  void _change(int by) => setState(() {
    switch (_kind) {
      case GoalKind.distance:
        _km = (_km + by).clamp(1, 99);
      case GoalKind.time:
        _minutes = (_minutes + by * 5).clamp(5, 300);
      case GoalKind.open:
    }
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final (value, unit, amount) = switch (_kind) {
      GoalKind.distance => ('$_km', 'kilometer', _km),
      GoalKind.time => ('$_minutes', 'menit', _minutes),
      GoalKind.open => ('Bebas', 'berhenti kapan saja', 0),
    };
    final open = _kind == GoalKind.open;

    Widget step(IconShape icon, String label, int by) => Opacity(
      opacity: open ? .4 : 1,
      child: RoundButton(
        icon: icon,
        label: label,
        size: 52,
        background: p.fill,
        onTap: open ? null : () => _change(by),
      ),
    );

    return SubPage(
      title: 'Mulai latihan',
      spacing: 24,
      footer: PrimaryButton(
        'Mulai ${_sport.label.toLowerCase()}',
        icon: AppIcons.play,
        height: 60,
        onTap: () => Navigator.of(context).pushReplacement(
          MaterialPageRoute<void>(
            builder: (_) => SessionPage(
              sport: _sport,
              title: _sport.label,
              goal: (kind: _kind, amount: amount),
            ),
          ),
        ),
      ),
      children: [
        Column(
          spacing: 10,
          children: [
            for (var row = 0; row < 2; row++)
              Row(
                spacing: 10,
                children: [
                  for (final sport in Sport.values.skip(row * 3).take(3))
                    Expanded(
                      child: SportTile(
                        sport: sport,
                        height: 100,
                        selected: sport == _sport,
                        onTap: () => _pick(sport),
                      ),
                    ),
                ],
              ),
          ],
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            const SectionTitle('Target sesi'),
            Segmented(
              options: [for (final kind in _kinds) kind.label],
              selected: _kinds.indexOf(_kind),
              onSelect: (i) => setState(() => _kind = _kinds[i]),
            ),
            CardBox(
              child: Row(
                spacing: 12,
                children: [
                  step(AppIcons.minus, 'Kurangi target', -1),
                  Expanded(
                    child: Column(
                      spacing: 4,
                      children: [
                        Text(value, style: Type.figure(52)),
                        Sub(unit),
                      ],
                    ),
                  ),
                  step(AppIcons.plus, 'Tambah target', 1),
                ],
              ),
            ),
          ],
        ),
        Column(
          children: [
            for (final (icon, name, status) in const [
              (AppIcons.watch, 'Jam tangan', 'Tersambung'),
              (AppIcons.pin, 'GPS', 'Sinyal kuat'),
            ])
              LineRow(
                minHeight: 56,
                last: icon == AppIcons.pin,
                children: [
                  AppIcon(icon, color: p.icon),
                  Expanded(child: Text(name)),
                  Sub(status),
                ],
              ),
          ],
        ),
      ],
    );
  }
}
