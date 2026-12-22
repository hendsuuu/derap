import 'package:derap/data/sample_data.dart';
import 'package:derap/screens/activity_page.dart';
import 'package:derap/screens/home_page.dart';
import 'package:derap/screens/onboarding_page.dart';
import 'package:derap/screens/profile_page.dart';
import 'package:derap/screens/session_page.dart';
import 'package:derap/screens/shell.dart';
import 'package:derap/screens/splash_page.dart';
import 'package:derap/screens/start_page.dart';
import 'package:derap/theme/motion.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support.dart';

void main() {
  testWidgets('splash moves on by itself, and targets reach the home page', (tester) async {
    await tester.openApp(const SplashPage(), wait: false);
    await tester.pump(const Duration(seconds: 3));
    expect(find.byType(OnboardingPage), findsNothing);
    await tester.pump(const Duration(milliseconds: 300));
    await tester.settle();
    expect(find.byType(OnboardingPage), findsOneWidget);
    expect(find.byType(SplashPage), findsNothing);

    await tester.tapAndSettle(find.text('Turunkan berat badan'));
    await tester.tapAndSettle(find.text('Lanjut'));
    await tester.tapAndSettle(find.text('Renang'));
    await tester.tapAndSettle(find.text('Lanjut'));
    expect(find.text('9.000'), findsOneWidget);
    for (var i = 0; i < 2; i++) {
      await tester.tapAndSettle(find.bySemanticsLabel('Tambah target Gerak'));
    }
    expect(find.text('10.000'), findsOneWidget);
    await tester.tapAndSettle(find.text('Buka beranda'));

    expect(find.byType(HomePage), findsOneWidget);
    expect(find.text('dari 10.000 langkah'), findsOneWidget);
    expect(find.text('65%'), findsOneWidget);
  });

  testWidgets('a tap skips the splash', (tester) async {
    await tester.openApp(const SplashPage(), wait: false);
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tapAt(const Offset(200, 400));
    await tester.settle();
    expect(find.byType(OnboardingPage), findsOneWidget);
  });

  testWidgets('back in onboarding returns to the previous step', (tester) async {
    await tester.openApp(const OnboardingPage());
    await tester.tapAndSettle(find.text('Lanjut'));
    expect(find.text('Badminton'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.settle();
    expect(find.text('Apa yang mau kamu kejar?'), findsOneWidget);
  });

  testWidgets('a session runs, pauses, locks, and lands in the history', (tester) async {
    await tester.openApp(const Shell());
    await tester.tapAndSettle(find.bySemanticsLabel('Mulai latihan'));
    expect(find.byType(StartPage), findsOneWidget);
    await tester.tapAndSettle(find.bySemanticsLabel('Tambah target'));
    await tester.tapAndSettle(find.text('Mulai lari'));
    expect(find.byType(SessionPage), findsOneWidget);
    expect(find.textContaining('km dari 7'), findsOneWidget);

    String clock() => tester
        .widgetList<Text>(find.byType(Text))
        .map((t) => t.data ?? '')
        .firstWhere((t) => RegExp(r'^\d+:\d\d$').hasMatch(t));

    final running = clock();
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(clock(), isNot(running));

    await tester.tapAndSettle(find.text('Jeda'));
    final paused = clock();
    await tester.pump(const Duration(seconds: 5));
    expect(clock(), paused);
    expect(find.text('Dijeda'), findsOneWidget);

    await tester.tapAndSettle(find.text('Kunci'));
    await tester.tapAndSettle(find.text('Selesai'));
    await tester.binding.handlePopRoute();
    await tester.settle();
    expect(find.byType(SessionPage), findsOneWidget);
    await tester.tapAndSettle(find.text('Buka'));
    await tester.tapAndSettle(find.text('Selesai'));

    expect(find.byType(SessionPage), findsNothing);
    expect(find.byType(ActivityPage), findsOneWidget);
    expect(find.text(paused), findsOneWidget);
    await tester.tapAndSettle(find.bySemanticsLabel('Kembali'));
    expect(find.byType(HomePage), findsOneWidget);
    expect(find.text('dari 45 menit'), findsNothing);
    await tester.tapAndSettle(find.text('Latihan'));
    expect(find.text('57'), findsOneWidget);
    expect(find.text('100%'), findsOneWidget);

    await tester.tapAndSettle(find.text('Aktivitas'));
    expect(find.textContaining('Desember: 20 sesi'), findsOneWidget);
    expect(find.text('Hari ini, baru saja'), findsWidgets);
  });

  testWidgets('sports without distance have no distance goal', (tester) async {
    await tester.openApp(const StartPage());
    expect(find.text('Jarak'), findsOneWidget);
    await tester.tapAndSettle(find.text('Yoga'));
    expect(find.text('Jarak'), findsNothing);
    expect(find.text('30'), findsOneWidget);
    await tester.tapAndSettle(find.text('Mulai yoga'));
    expect(find.text('kkal terbakar'), findsOneWidget);
    expect(find.text('dari 30 menit'), findsOneWidget);
  });

  testWidgets('every activity opens its own details', (tester) async {
    for (final a in Sample.activities) {
      await tester.openApp(const Shell(initial: AppTab.activity), size: const Size(390, 1600));
      await tester.tapAndSettle(find.text(a.title));
      expect(find.byType(ActivityPage), findsOneWidget);
      expect(find.text(a.note), findsOneWidget);
      expect(
        find.text('Pace per kilometer'),
        a.splits.isEmpty ? findsNothing : findsOneWidget,
      );
    }
  });

  testWidgets('filters, including one with nothing in it', (tester) async {
    await tester.openApp(const Shell(initial: AppTab.activity), size: const Size(390, 1600));
    await tester.tapAndSettle(find.text('Lari'));
    expect(find.text('Lari interval'), findsOneWidget);
    expect(find.text('Yoga pemulihan'), findsNothing);
    await tester.tapAndSettle(find.text('Sepeda'));
    expect(find.text('Belum ada sepeda bulan ini'), findsOneWidget);
  });

  testWidgets('charts answer to a tap, and ranges change the numbers', (tester) async {
    await tester.openApp(const Shell(initial: AppTab.analytics), size: const Size(390, 2600));
    expect(find.text('5j 18m'), findsOneWidget);
    expect(find.text('Hari ini'), findsOneWidget);
    final chart = tester.getRect(find.bySemanticsLabel(RegExp('^Grafik waktu latihan')));
    await tester.tapAt(chart.centerLeft + const Offset(50, 0));
    await tester.settle();
    expect(find.text('Rabu 16 Des'), findsOneWidget);
    expect(find.text('52 menit'), findsOneWidget);

    await tester.tapAndSettle(find.text('4 minggu'));
    expect(find.text('18j 21m'), findsOneWidget);
    await tester.tapAndSettle(find.text('12 bulan'));
    expect(find.text('155 jam'), findsOneWidget);
    await tester.tapAndSettle(find.text('7 hari'));
    expect(find.text('Rabu 16 Des'), findsOneWidget);
  });

  testWidgets('water, dark mode, and the back button between tabs', (tester) async {
    await tester.openApp(const Shell(), size: const Size(390, 2000));
    expect(find.text('1,5'), findsOneWidget);
    await tester.tapAndSettle(find.bySemanticsLabel('Tambah 250 mililiter'));
    expect(find.text('1,75'), findsOneWidget);

    await tester.tapAndSettle(find.text('Profil'));
    expect(find.byType(ProfilePage), findsOneWidget);
    await tester.tapAndSettle(find.text('Mode gelap'));
    expect(Theme.of(tester.element(find.byType(ProfilePage))).brightness, Brightness.dark);

    await tester.binding.handlePopRoute();
    await tester.settle();
    expect(find.text('Sore, Raka'), findsOneWidget);
  });

  testWidgets('controls without a screen say so', (tester) async {
    await tester.openApp(const Shell());
    await tester.tap(find.bySemanticsLabel('Notifikasi, 2 baru'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.textContaining('belum tersedia'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    await tester.settle();
  });

  testWidgets('a chart plays after a single jump brings it into view', (tester) async {
    var progress = 0.0;
    final scroll = ScrollController();
    addTearDown(scroll.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: ListView(
          controller: scroll,
          children: [
            const SizedBox(height: 700),
            Play(
              ms: 500,
              builder: (_, clock, _) {
                progress = clock.at(0, 500);
                return const SizedBox(height: 60);
              },
            ),
            const SizedBox(height: 700),
          ],
        ),
      ),
    );
    await tester.settle();
    expect(progress, 0);
    scroll.jumpTo(400);
    await tester.settle();
    expect(progress, 1);
  });

  testWidgets('reduced motion shows the finished chart at once', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(
      disableAnimations: true,
    );
    final seen = <double>[];
    await tester.pumpWidget(
      MediaQuery.fromView(
        view: tester.view,
        child: Play(
          ms: 1000,
          builder: (_, clock, _) {
            seen.add(clock.at(0, 1000));
            return const SizedBox();
          },
        ),
      ),
    );
    expect(seen, [1]);
    tester.platformDispatcher.clearAllTestValues();
  });
}
