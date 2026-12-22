import 'package:material_ui/material_ui.dart';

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

class FoodPage extends StatelessWidget {
  const FoodPage({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.palette, state = AppScope.watch(context);
    final eaten = Sample.meals.fold(0, (sum, m) => sum + m.kcal);
    return SubPage(
      title: 'Makan dan minum',
      children: [
        CardBox(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 18,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                spacing: 12,
                children: [
                  Expanded(
                    child: StatBlock(
                      thousands(Sample.kcalTarget - eaten),
                      'kkal lagi hari ini',
                      size: 60,
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    spacing: 4,
                    children: [
                      Text(
                        '${thousands(eaten)} / ${thousands(Sample.kcalTarget)}',
                        style: Type.figure(22),
                      ),
                      const Sub('sudah dimakan'),
                    ],
                  ),
                ],
              ),
              Meter(value: eaten / Sample.kcalTarget, color: p.food),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 14,
                children: [
                  for (final macro in Sample.macros)
                    Expanded(
                      child: MergeSemantics(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: 7,
                          children: [
                            Text(macro.name, style: Type.body(14, weight: 600)),
                            Meter(
                              value: macro.eaten / macro.target,
                              color: p.food,
                              height: 8,
                            ),
                            Sub('${macro.eaten} / ${macro.target} g'),
                          ],
                        ),
                      ),
                    ),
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
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 4,
                      children: [
                        const SectionTitle('Air putih'),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          spacing: 6,
                          children: [
                            Text(
                              decimal(state.cups * AppState.cupLitres),
                              style: Type.figure(40),
                            ),
                            const Sub('dari 2,5 L'),
                          ],
                        ),
                      ],
                    ),
                  ),
                  _AddCup(onTap: state.addCup),
                ],
              ),
              _Cups(filled: state.cups),
            ],
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Padding(
              padding: EdgeInsets.only(top: 10, bottom: 4),
              child: SectionTitle('Hari ini'),
            ),
            for (final meal in Sample.meals)
              LineRow(
                minHeight: 72,
                children: [
                  Expanded(child: TwoLines(meal.name, meal.when)),
                  Text('${meal.kcal}', style: Type.figure(22)),
                  const Sub('kkal'),
                ],
              ),
            Pressable(
              onTap: () => context.notInSample('Catat makan'),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 64),
                child: Row(
                  spacing: 10,
                  children: [
                    AppIcon(AppIcons.plus, size: 20, stroke: 2, color: p.link),
                    Text(
                      'Catat makan malam',
                      style: Type.body(15, weight: 650, color: p.link),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _AddCup extends StatelessWidget {
  const _AddCup({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Pressable(
    onTap: onTap,
    label: 'Tambah 250 mililiter',
    radius: 24,
    child: Container(
      height: 48,
      padding: const EdgeInsets.only(left: 14, right: 18),
      decoration: BoxDecoration(
        color: context.palette.waterButton,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 6,
        children: [
          const AppIcon(AppIcons.plus, size: 18, stroke: 2.4, color: Palette.onStrong),
          Text('250 ml', style: Type.body(14, weight: 650, color: Palette.onStrong)),
        ],
      ),
    ),
  );
}

/// Ten glasses that fill from the bottom.
class _Cups extends StatelessWidget {
  const _Cups({required this.filled});

  final int filled;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Semantics(
      label: '$filled dari ${AppState.maxCups} gelas',
      child: Row(
        spacing: 5,
        children: [
          for (var i = 0; i < AppState.maxCups; i++)
            Expanded(
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(4),
                  bottom: Radius.circular(9),
                ),
                child: Container(
                  height: 44,
                  color: p.fill,
                  alignment: Alignment.bottomCenter,
                  child: AnimatedContainer(
                    duration: MediaQuery.disableAnimationsOf(context)
                        ? Duration.zero
                        : const Duration(milliseconds: 450),
                    curve: kEase,
                    height: i < filled ? 44 : 0,
                    color: p.water,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
