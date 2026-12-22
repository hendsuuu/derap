import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../charts/track.dart';
import '../data/models.dart';
import '../state/app_state.dart';
import '../theme/format.dart';
import '../theme/icons.dart';
import '../theme/palette.dart';
import '../theme/type.dart';
import '../widgets/app_icon.dart';
import '../widgets/common.dart';
import '../widgets/pressable.dart';
import 'activity_page.dart';

enum GoalKind {
  distance('Jarak'),
  time('Waktu'),
  open('Bebas');

  const GoalKind(this.label);
  final String label;
}

/// Kilometres for a distance goal, minutes for a time goal.
typedef SessionGoal = ({GoalKind kind, int amount});

/// A running session. Sample data: it opens part way through, and time, pace
/// and heart rate are simulated rather than measured.
class SessionPage extends StatefulWidget {
  const SessionPage({
    super.key,
    required this.sport,
    required this.title,
    required this.goal,
  });

  const SessionPage.tempoRun({super.key})
    : sport = Sport.run,
      title = 'Lari tempo',
      goal = const (kind: GoalKind.distance, amount: 6);

  static const startSeconds = 1166;

  final Sport sport;
  final String title;
  final SessionGoal goal;

  @override
  State<SessionPage> createState() => _SessionPageState();
}

class _SessionPageState extends State<SessionPage> {
  late final Timer _timer;
  int _seconds = SessionPage.startSeconds;
  bool _running = true;
  bool _locked = false;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_running) setState(() => _seconds++);
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  Sport get _sport => widget.sport;
  double get _km => _sport.hasDistance ? _seconds / _sport.secondsPerKm! : 0;
  int get _kcal => (_seconds / 60 * _sport.kcalPerMinute).round();
  int get _heart => _running ? 156 + _seconds % 4 : 132;

  /// How far round the current lap. A lap is a kilometre, or the time goal,
  /// or ten minutes when there is neither.
  double get _lap {
    if (_sport.hasDistance) return _km % 1;
    final lap = widget.goal.kind == GoalKind.time ? widget.goal.amount * 60 : 600;
    return _seconds >= lap && widget.goal.kind == GoalKind.time ? 1 : _seconds % lap / lap;
  }

  String get _dialCaption {
    if (!_sport.hasDistance) return 'kkal terbakar';
    final goal = widget.goal;
    final of = goal.kind == GoalKind.distance ? 'km dari ${goal.amount}' : 'km';
    return '$of. Putaran ke-${_km.floor() + 1}';
  }

  String get _status {
    if (!_running) return 'Dijeda';
    final goal = widget.goal;
    return goal.kind == GoalKind.time ? 'dari ${goal.amount} menit' : 'Waktu berjalan';
  }

  List<Stat> get _stats => [
    switch (_sport) {
      Sport.run => (value: pace(341), label: 'pace per km'),
      Sport.bike => (value: '25,7', label: 'km per jam'),
      Sport.swim => (value: pace(120), label: 'per 100 m'),
      _ => (value: '148', label: 'bpm rata-rata'),
    },
    (value: '$_heart', label: 'bpm, zona 3'),
    if (_sport.hasDistance)
      (value: '$_kcal', label: 'kkal')
    else
      (value: '164', label: 'bpm puncak'),
  ];

  void _finish() {
    final minutes = _seconds ~/ 60;
    final distance = decimal(_km, fixed: true);
    final whole = _km.floor();
    final activity = Activity(
      sport: _sport,
      title: widget.title,
      when: 'Hari ini, baru saja',
      date: 'Selasa 22 Desember, baru saja',
      primary: _sport.hasDistance ? '$distance km' : '$minutes mnt',
      secondary: _sport.hasDistance ? clockTime(_seconds) : '$_kcal kkal',
      minutes: minutes,
      km: _km,
      stats: [
        if (_sport.hasDistance) (value: distance, label: 'kilometer'),
        (value: clockTime(_seconds), label: 'durasi'),
        (value: '$_kcal', label: 'kkal'),
        (value: '148', label: 'bpm rata-rata, puncak 164'),
      ],
      zones: [2, 3, minutes - 8, 3, 0],
      splits: _sport == Sport.run
          ? [
              for (var i = 0; i < whole; i++) const [346, 342, 338, 340][i % 4],
            ]
          : const [],
      hasRoute: _sport == Sport.run,
      note: 'Sesi contoh dari penghitung waktu di aplikasi.',
    );
    AppScope.read(context).addActivity(activity);
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => ActivityPage(activity)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    const white = Palette.onStrong;
    const quiet = Palette.onSession2;

    Widget small(IconShape icon, String name, VoidCallback? onTap, {bool on = false}) =>
        Pressable(
          onTap: onTap,
          selected: on ? true : null,
          radius: 16,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 8,
            children: [
              Container(
                width: 60,
                height: 60,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: white.withValues(alpha: on ? .4 : .14),
                  shape: BoxShape.circle,
                ),
                child: AppIcon(icon, size: 23, stroke: 2, color: white),
              ),
              Text(name, style: Type.body(13, color: quiet)),
            ],
          ),
        );

    return PopScope(
      canPop: !_locked,
      child: StatusBar(
        onDark: true,
        child: Scaffold(
          backgroundColor: p.session,
          body: DefaultTextStyle.merge(
            style: const TextStyle(color: white),
            child: LayoutBuilder(
              builder: (context, box) => SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: box.maxHeight),
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      20,
                      topInset(context) + 12,
                      20,
                      32 + bottomInset(context),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      spacing: 32,
                      children: [
                        Column(
                          spacing: 22,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Semantics(
                                    header: true,
                                    child: Text(widget.title, style: Type.title(26)),
                                  ),
                                ),
                                const AppIcon(AppIcons.pin, size: 18, color: quiet),
                                const SizedBox(width: 8),
                                Text(
                                  _sport.hasDistance ? 'GPS kuat' : 'Jam tersambung',
                                  style: Type.body(14, color: quiet),
                                ),
                              ],
                            ),
                            _dial(quiet),
                            Column(
                              spacing: 2,
                              children: [
                                Text(clockTime(_seconds), style: Type.figure(88)),
                                Text(_status, style: Type.body(14, color: quiet)),
                              ],
                            ),
                            Container(
                              padding: const EdgeInsets.only(top: 18),
                              decoration: BoxDecoration(
                                border: Border(
                                  top: BorderSide(color: white.withValues(alpha: .18)),
                                ),
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                spacing: 8,
                                children: [
                                  for (final stat in _stats)
                                    Expanded(
                                      child: StatBlock(
                                        stat.value,
                                        stat.label,
                                        size: 34,
                                        captionColor: quiet,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            Semantics(
                              label: 'Detak jantung di zona 3 dari 5',
                              child: Row(
                                spacing: 3,
                                children: [
                                  for (var zone = 1; zone <= 5; zone++)
                                    Expanded(
                                      child: Container(
                                        height: 10,
                                        decoration: BoxDecoration(
                                          color: zone == 3
                                              ? Palette.lap
                                              : white.withValues(alpha: .16),
                                          borderRadius: BorderRadius.circular(3),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 292),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Opacity(
                                opacity: _locked ? .4 : 1,
                                child: small(
                                  AppIcons.stop,
                                  'Selesai',
                                  _locked ? null : _finish,
                                ),
                              ),
                              Opacity(
                                opacity: _locked ? .4 : 1,
                                child: _pauseButton(p, quiet),
                              ),
                              small(
                                AppIcons.lock,
                                _locked ? 'Buka' : 'Kunci',
                                () => setState(() => _locked = !_locked),
                                on: _locked,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _dial(Color quiet) => FittedBox(
    fit: BoxFit.fitWidth,
    child: SizedBox(
      width: 350,
      height: 210,
      child: Stack(
        children: [
          Positioned.fill(
            child: TweenAnimationBuilder(
              tween: Tween<double>(end: _lap),
              duration: const Duration(seconds: 1),
              builder: (context, lap, _) => CustomPaint(
                painter: LapPainter(
                  lap,
                  Palette.lap,
                  Palette.onStrong.withValues(alpha: .13),
                  stroke: 22,
                  finish: Palette.onStrong,
                ),
              ),
            ),
          ),
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: 4,
              children: [
                Text(
                  _sport.hasDistance ? decimal(_km, fixed: true) : '$_kcal',
                  textScaler: TextScaler.noScaling,
                  style: Type.figure(76),
                ),
                Text(
                  _dialCaption,
                  textScaler: TextScaler.noScaling,
                  style: Type.body(14, color: quiet),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );

  Widget _pauseButton(Palette p, Color quiet) => Pressable(
    onTap: _locked
        ? null
        : () {
            HapticFeedback.mediumImpact();
            setState(() => _running = !_running);
          },
    radius: 42,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 8,
      children: [
        Container(
          width: 124,
          height: 84,
          alignment: Alignment.center,
          decoration: BoxDecoration(color: p.cta, borderRadius: BorderRadius.circular(42)),
          child: AppIcon(
            _running ? AppIcons.pause : AppIcons.play,
            size: 34,
            color: Palette.onStrong,
          ),
        ),
        Text(_running ? 'Jeda' : 'Lanjut', style: Type.body(13, color: quiet)),
      ],
    ),
  );
}
