import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../charts/track.dart';
import '../theme/motion.dart';
import '../theme/palette.dart';
import '../theme/type.dart';
import '../widgets/common.dart';
import 'onboarding_page.dart';

/// The only screen that is red from edge to edge.
class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  late final Timer _timer = Timer(const Duration(milliseconds: 3200), _continue);

  @override
  void initState() {
    super.initState();
    _timer;
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  void _continue() {
    _timer.cancel();
    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 380),
        pageBuilder: (_, _, _) => const OnboardingPage(),
        transitionsBuilder: (_, animation, _, child) =>
            FadeTransition(opacity: animation, child: child),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final brand = context.palette.brand;
    return StatusBar(
      onDark: true,
      child: Scaffold(
        backgroundColor: brand,
        body: Semantics(
          button: true,
          label: 'Derap. Setiap langkah tercatat. Ketuk untuk lanjut',
          excludeSemantics: true,
          onTap: _continue,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _continue,
            child: Stack(
              children: [
                Positioned.fill(
                  child: LogoLanes(
                    background: brand,
                    lanes: const [Palette.splashInk, Palette.onStrong, Palette.splashPink],
                    numbers: const [Palette.onStrong, Palette.splashInk, Palette.splashInk],
                  ),
                ),
                Positioned(
                  left: 24,
                  right: 24,
                  bottom: 56 + bottomInset(context),
                  child: Rise(
                    delay: 500,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 14,
                      children: [
                        Text(
                          'Derap',
                          textScaler: TextScaler.noScaling,
                          style: Type.title(
                            104,
                            weight: FontWeight.w800,
                            color: Palette.onStrong,
                          ).copyWith(height: .9, letterSpacing: -2),
                        ),
                        Text(
                          'Setiap langkah tercatat.',
                          style: Type.body(18, color: Palette.onBrand2),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
