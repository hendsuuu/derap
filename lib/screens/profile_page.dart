import 'package:material_ui/material_ui.dart';

import '../data/sample_data.dart';
import '../state/app_state.dart';
import '../theme/format.dart';
import '../theme/icons.dart';
import '../theme/palette.dart';
import '../theme/type.dart';
import '../widgets/app_icon.dart';
import '../widgets/common.dart';
import 'body_page.dart';
import 'challenge_page.dart';
import 'onboarding_page.dart';
import 'program_page.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.palette, state = AppScope.watch(context);
    return ListView(
      padding: EdgeInsets.fromLTRB(20, topInset(context) + 12, 20, 24),
      children: [
        Row(
          spacing: 16,
          children: [
            Container(
              width: 72,
              height: 72,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: p.strong, shape: BoxShape.circle),
              child: Text(
                Sample.initials,
                textScaler: TextScaler.noScaling,
                style: Type.figure(30, color: Palette.onStrong),
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 2,
                children: [
                  Semantics(header: true, child: Text(Sample.name, style: Type.title(32))),
                  const Sub('Bergabung sejak Maret 2025'),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        StatCard([
          ('${state.yearHours.round()}', 'jam tahun ini'),
          ('${state.yearSessions}', 'sesi'),
          ('${state.yearKm.round()}', 'kilometer'),
        ], size: 30),
        const SizedBox(height: 22),
        const SectionTitle('Kemajuan'),
        _LinkRow(
          AppIcons.calendar,
          'Program 10K',
          'Minggu 5 dari 8',
          onTap: () => context.open(const ProgramPage()),
        ),
        _LinkRow(
          AppIcons.trophy,
          'Tantangan dan lencana',
          '4 lencana',
          onTap: () => context.open(const ChallengePage()),
        ),
        _LinkRow(
          AppIcons.scale,
          'Berat badan',
          '71,4 kg',
          last: true,
          onTap: () => context.open(const BodyPage()),
        ),
        const SizedBox(height: 22),
        const SectionTitle('Target harian'),
        for (final (name, value, color) in [
          ('Gerak', '${thousands(state.stepTarget)} langkah', p.move),
          ('Latihan', '${state.minuteTarget} menit', p.train),
          ('Tidur', '${decimal(state.sleepTarget)} jam', p.sleep),
        ])
          LineRow(
            minHeight: 56,
            last: name == 'Tidur',
            children: [
              SizedBox(width: 22, child: Center(child: LaneDot(color))),
              Expanded(child: Text(name)),
              Text(value, style: Type.figure(20)),
            ],
          ),
        const SizedBox(height: 22),
        const SectionTitle('Pengaturan'),
        const _InfoRow(AppIcons.watch, 'Jam tangan', 'Sinkron 2 menit lalu'),
        _DarkSwitch(on: state.dark, onTap: state.toggleDark),
        const _InfoRow(AppIcons.bell, 'Pengingat latihan', '17.00'),
        const _InfoRow(AppIcons.ruler, 'Satuan', 'Kilometer, kg'),
        _LinkRow(
          AppIcons.shield,
          'Data dan privasi',
          null,
          last: true,
          onTap: () => context.notInSample('Data dan privasi'),
        ),
      ],
    );
  }
}

class _LinkRow extends StatelessWidget {
  const _LinkRow(this.icon, this.name, this.detail, {required this.onTap, this.last = false});

  final IconShape icon;
  final String name;
  final String? detail;
  final VoidCallback onTap;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return LineRow(
      onTap: onTap,
      last: last,
      children: [
        AppIcon(icon, color: p.icon),
        Expanded(child: Text(name)),
        if (detail != null) Sub(detail!),
        AppIcon(AppIcons.forward, size: 18, color: p.ink2),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow(this.icon, this.name, this.detail);

  final IconShape icon;
  final String name, detail;

  @override
  Widget build(BuildContext context) => LineRow(
    children: [
      AppIcon(icon, color: context.palette.icon),
      Expanded(child: Text(name)),
      Sub(detail),
    ],
  );
}

class _DarkSwitch extends StatelessWidget {
  const _DarkSwitch({required this.on, required this.onTap});

  final bool on;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Semantics(
      toggled: on,
      child: LineRow(
        onTap: onTap,
        children: [
          AppIcon(AppIcons.moon, color: p.icon),
          const Expanded(child: Text('Mode gelap')),
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 52,
            height: 32,
            padding: const EdgeInsets.all(4),
            alignment: on ? Alignment.centerRight : Alignment.centerLeft,
            decoration: BoxDecoration(
              color: on ? p.accent : p.heat[1],
              borderRadius: BorderRadius.circular(16),
            ),
            child: Container(
              width: 24,
              height: 24,
              decoration: const BoxDecoration(color: Palette.onStrong, shape: BoxShape.circle),
            ),
          ),
        ],
      ),
    );
  }
}
