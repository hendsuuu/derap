import 'package:derap/app.dart';
import 'package:derap/data/sample_data.dart';
import 'package:derap/screens/activity_page.dart';
import 'package:derap/screens/body_page.dart';
import 'package:derap/screens/challenge_page.dart';
import 'package:derap/screens/food_page.dart';
import 'package:derap/screens/heart_page.dart';
import 'package:derap/screens/onboarding_page.dart';
import 'package:derap/screens/program_page.dart';
import 'package:derap/screens/session_page.dart';
import 'package:derap/screens/shell.dart';
import 'package:derap/screens/sleep_page.dart';
import 'package:derap/screens/splash_page.dart';
import 'package:derap/screens/start_page.dart';
import 'package:derap/state/app_state.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Every page, by the name its screenshot gets.
final pages = <String, Widget Function()>{
  'splash': () => const SplashPage(),
  'pengenalan': () => const OnboardingPage(),
  'beranda': () => const Shell(),
  'mulai': () => const StartPage(),
  'sesi': () => const SessionPage.tempoRun(),
  'aktivitas': () => const Shell(initial: AppTab.activity),
  'detail-lari': () => ActivityPage(Sample.activities[2]),
  'detail-gym': () => ActivityPage(Sample.activities[0]),
  'analitik': () => const Shell(initial: AppTab.analytics),
  'tidur': () => const SleepPage(),
  'jantung': () => const HeartPage(),
  'makan': () => const FoodPage(),
  'berat': () => const BodyPage(),
  'program': () => const ProgramPage(),
  'tantangan': () => const ChallengePage(),
  'profil': () => const Shell(initial: AppTab.profile),
};

/// Tests otherwise draw every letter as a square, which hides real overflows.
Future<void> loadFonts() async {
  TestWidgetsFlutterBinding.ensureInitialized();
  Future<ByteData> file(String name) => rootBundle.load('assets/fonts/$name.ttf');
  final saira = FontLoader('SairaCondensed');
  for (final weight in const ['Medium', 'SemiBold', 'Bold', 'ExtraBold']) {
    saira.addFont(file('SairaCondensed-$weight'));
  }
  await saira.load();
  await (FontLoader('HankenGrotesk')..addFont(file('HankenGrotesk'))).load();
}

extension AppTester on WidgetTester {
  /// Starts the app on [page] and lets the entrance animations finish.
  Future<void> openApp(
    Widget page, {
    Size size = const Size(390, 844),
    double textScale = 1,
    double pixelRatio = 1,
    bool dark = false,
    bool wait = true,
  }) async {
    view
      ..devicePixelRatio = pixelRatio
      ..physicalSize = size * pixelRatio
      ..padding = FakeViewPadding(top: 47 * pixelRatio, bottom: 34 * pixelRatio);
    platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(view.reset);
    addTearDown(platformDispatcher.clearAllTestValues);
    await pumpWidget(DerapApp(key: UniqueKey(), home: page));
    if (dark) state.toggleDark();
    if (wait) await settle();
  }

  /// Like pumpAndSettle, but works with the session clock running.
  Future<void> settle() async {
    for (var i = 0; i < 6; i++) {
      await pump(const Duration(milliseconds: 400));
    }
  }

  Future<void> tapAndSettle(Finder finder) async {
    await ensureVisible(finder);
    await pump();
    await tap(finder);
    await settle();
  }

  AppState get state => AppScope.read(element(find.byType(Scaffold).first));
}
