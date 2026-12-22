import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:derap/app.dart';
import 'package:derap/charts/painting.dart';
import 'package:derap/charts/track.dart';
import 'package:derap/data/sample_data.dart';
import 'package:derap/screens/activity_page.dart';
import 'package:derap/screens/body_page.dart';
import 'package:derap/screens/food_page.dart';
import 'package:derap/screens/heart_page.dart';
import 'package:derap/screens/session_page.dart';
import 'package:derap/screens/shell.dart';
import 'package:derap/screens/sleep_page.dart';
import 'package:derap/screens/splash_page.dart';
import 'package:derap/state/app_state.dart';
import 'package:derap/theme/motion.dart';
import 'package:derap/theme/palette.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../test/support.dart';

/// Films the real app, one frame at a time, inside a drawn phone. Every scene
/// becomes a clip and `tool/preview.dart` joins them. Needs ffmpeg.
const out = String.fromEnvironment('out', defaultValue: 'build/preview');
const width = int.fromEnvironment('width', defaultValue: 1920);
const height = int.fromEnvironment('height', defaultValue: 1080);
const fps = int.fromEnvironment('fps', defaultValue: 60);

const _light = Color(0xFFDFDEE5);
const _dark = Color(0xFF1F1C23);

void main() {
  setUpAll(loadFonts);

  scene('1-splash', (film) async {
    film.stage
      ..background = Palette.light.brand
      ..show('center', const SplashPage());
    await film.hold(2400);
  });

  scene('2-home', (film) async {
    film.stage.show('center', const Shell());
    await film.hold(1500);
    await film.tap(film.text('Latihan'));
    await film.hold(450);
    await film.tap(film.text('Tidur').first);
    await film.hold(450);
    await film.scroll(film.text('Sore, Raka'), 430);
    await film.hold(350);
    await film.tap(film.label('Tambah 250 mililiter'));
    await film.hold(700);
  });

  scene('3-session', (film) async {
    film.stage.show('center', const Shell());
    await film.skip(2000);
    await film.hold(200);
    await film.tap(film.label('Mulai latihan'));
    await film.hold(600);
    await film.tap(film.label('Tambah target'));
    await film.hold(150);
    await film.tap(film.text('Mulai lari'));
    await film.hold(1900);
    await film.tap(film.text('Selesai'));
    await film.hold(1900);
  });

  scene('4-analytics', (film) async {
    film.stage.show('center', const Shell(initial: AppTab.analytics));
    await film.hold(1150);
    await film.tap(film.text('12 bulan'));
    await film.hold(1000);
    await film.scroll(film.text('Waktu latihan'), 610);
    await film.hold(500);
    await film.drag(film.label(RegExp('^Detak istirahat')).last, from: .97, to: .3, ms: 1200);
    await film.hold(150);
    film.stage
      ..show('left', const SleepPage())
      ..show('right', const HeartPage());
    await film.animate(700, (t) => film.stage.spread = t);
    await film.hold(1100);
  });

  scene('5-dark', (film) async {
    film.stage
      ..spread = 1
      ..show('left', const Shell(initial: AppTab.activity))
      ..show('right', const Shell(initial: AppTab.analytics))
      ..show('center', const Shell(initial: AppTab.profile));
    await film.skip(1500);
    await film.scroll(film.text('Kemajuan'), 330, filmed: false);
    await film.hold(350);
    await film.tap(film.text('Mode gelap'));
    for (final side in const ['left', 'right']) {
      film.state(side).toggleDark();
    }
    await film.animate(
      350,
      (t) => film.stage.background = Color.lerp(_light, _dark, t)!,
    );
    await film.hold(350);
    await film.tap(film.text('Beranda'));
    await film.hold(1900);
  });

  still('cover', (film) async {
    film.stage
      ..spread = 1
      ..show('left', const SplashPage())
      ..show('right', const Shell(initial: AppTab.analytics))
      ..show('center', const Shell());
  }, ms: 2200);

  still('session', (film) async {
    film.stage
      ..spread = 1
      ..show('left', ActivityPage(Sample.activities[2]))
      ..show('right', const HeartPage())
      ..show('center', const SessionPage.tempoRun());
  });

  still('analytics', (film) async {
    film.stage
      ..spread = 1
      ..show('left', const FoodPage())
      ..show('right', const BodyPage())
      ..show('center', const Shell(initial: AppTab.analytics));
    await film.skip(1500);
    await film.tap(film.text('4 minggu'));
  });

  still('dark', (film) async {
    film.stage
      ..background = _dark
      ..spread = 1
      ..show('left', const SleepPage())
      ..show('right', const Shell(initial: AppTab.analytics))
      ..show('center', const Shell());
    await film.skip(100);
    for (final phone in const ['left', 'center', 'right']) {
      film.state(phone).toggleDark();
    }
  });
}

void scene(String name, Future<void> Function(Film film) play) {
  testWidgets(name, timeout: const Timeout(Duration(minutes: 8)), (tester) async {
    final film = await Film.start(tester);
    await film.open('$out/$name.mkv');
    await play(film);
    await film.close();
  });
}

void still(String name, Future<void> Function(Film film) arrange, {int ms = 2600}) {
  testWidgets(name, (tester) async {
    final film = await Film.start(tester);
    await arrange(film);
    await film.skip(ms);
    await film.save('$out/$name.png');
    await film.finish();
  });
}

/// Runs the app under a fake clock and hands every frame to ffmpeg.
class Film {
  Film._(this.tester, this.stage);

  static Future<Film> start(WidgetTester tester) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(width * 1.0, height * 1.0);
    addTearDown(tester.view.reset);
    debugDisableShadows = false;
    final stage = Stage();
    addTearDown(stage.dispose);
    await tester.pumpWidget(StageView(stage));
    return Film._(tester, stage);
  }

  final WidgetTester tester;
  final Stage stage;
  late final Process _ffmpeg;
  bool _filming = false;

  static const _step = Duration(microseconds: 1000000 ~/ fps);

  Future<void> open(String path) => tester.runAsync(() async {
    File(path).parent.createSync(recursive: true);
    _ffmpeg = await Process.start('ffmpeg', [
      ...['-y', '-loglevel', 'error', '-f', 'rawvideo', '-pix_fmt', 'rgba'],
      ...['-s', '${width}x$height', '-r', '$fps', '-i', '-'],
      ...['-c:v', 'libx264rgb', '-qp', '0', '-preset', 'ultrafast', path],
    ]);
    _ffmpeg.stderr.listen(stderr.add);
    _filming = true;
  });

  Future<void> close() async {
    await tester.runAsync(() async {
      await _ffmpeg.stdin.close();
      expect(await _ffmpeg.exitCode, 0);
    });
    await finish();
  }

  Future<void> finish() async {
    await tester.pumpWidget(const SizedBox());
    debugDisableShadows = true;
  }

  Future<ui.Image> _picture() {
    final layer = tester.binding.renderViews.first.debugLayer! as OffsetLayer;
    return layer.toImage(Offset.zero & tester.view.physicalSize);
  }

  Future<void> _frame() async {
    await tester.pump(_step);
    if (!_filming) return;
    await tester.runAsync(() async {
      final image = await _picture();
      final pixels = await image.toByteData();
      image.dispose();
      _ffmpeg.stdin.add(pixels!.buffer.asUint8List());
      await _ffmpeg.stdin.flush();
    });
  }

  Future<void> save(String path) => tester.runAsync(() async {
    final image = await _picture();
    final png = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    File(path)
      ..parent.createSync(recursive: true)
      ..writeAsBytesSync(png!.buffer.asUint8List());
  });

  Future<void> hold(int ms) async {
    for (var i = 0; i < ms * fps / 1000; i++) {
      await _frame();
    }
  }

  /// Lets time pass without filming it.
  Future<void> skip(int ms) async {
    for (var t = 0; t < ms; t += 50) {
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  Future<void> animate(
    int ms,
    FutureOr<void> Function(double t) change, {
    Curve curve = kEase,
  }) async {
    final frames = (ms * fps / 1000).ceil();
    for (var i = 1; i <= frames; i++) {
      await change(curve.transform(i / frames));
      await _frame();
    }
  }

  Finder _in(Finder finder) =>
      find.descendant(of: find.byKey(const ValueKey('center')), matching: finder);
  Finder text(String text) => _in(find.text(text));
  Finder label(Pattern label) => _in(find.bySemanticsLabel(label));

  AppState state(String phone) => AppScope.read(
    tester.element(
      find.descendant(of: find.byKey(ValueKey(phone)), matching: find.byType(Scaffold)).first,
    ),
  );

  Future<void> tap(Finder finder) async {
    final at = tester.getCenter(finder);
    await animate(180, (t) => stage.finger = (at: at, shown: t));
    final gesture = await tester.startGesture(at);
    await hold(90);
    await gesture.up();
    await animate(200, (t) => stage.finger = (at: at, shown: 1 - t));
  }

  /// Slides a finger across a chart; [from] and [to] are parts of its width.
  Future<void> drag(
    Finder finder, {
    required double from,
    required double to,
    required int ms,
  }) async {
    final box = tester.getRect(finder);
    Offset at(double x) => Offset(box.left + box.width * x, box.center.dy);
    await animate(180, (t) => stage.finger = (at: at(from), shown: t));
    final gesture = await tester.startGesture(at(from));
    await animate(ms, curve: Curves.easeInOut, (t) {
      final now = at(from + (to - from) * t);
      stage.finger = (at: now, shown: 1);
      return gesture.moveTo(now);
    });
    await gesture.up();
    await animate(200, (t) => stage.finger = (at: at(to), shown: 1 - t));
  }

  /// Scrolls the list that holds [inside].
  Future<void> scroll(Finder inside, double by, {bool filmed = true}) async {
    final position = Scrollable.of(tester.element(inside.first)).position;
    final from = position.pixels;
    if (!filmed) {
      position.jumpTo(from + by);
      return skip(400);
    }
    await animate(
      900,
      curve: Curves.easeInOutCubic,
      (t) => position.jumpTo(from + by * t),
    );
  }
}

/// What stands on the stage. The film changes it between frames.
class Stage extends ChangeNotifier {
  final Map<String, Widget> phones = {};
  Color _background = _light;
  double _spread = 0;
  ({Offset at, double shown}) _finger = (at: Offset.zero, shown: 0);

  Color get background => _background;
  set background(Color value) {
    _background = value;
    notifyListeners();
  }

  /// 0 keeps the outer phones out of sight, 1 has them beside the middle one.
  double get spread => _spread;
  set spread(double value) {
    _spread = value;
    notifyListeners();
  }

  ({Offset at, double shown}) get finger => _finger;
  set finger(({Offset at, double shown}) value) {
    _finger = value;
    notifyListeners();
  }

  void show(String place, Widget page) {
    phones[place] = DerapApp(home: page);
    notifyListeners();
  }
}

class StageView extends StatelessWidget {
  const StageView(this.stage, {super.key});

  final Stage stage;

  static const _scale = height * .9 / 864;

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: TextDirection.ltr,
    child: ListenableBuilder(
      listenable: stage,
      builder: (context, _) => Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(painter: _Ground(stage.background)),
          ),
          for (final (place, side) in const [('left', -1), ('right', 1), ('center', 0)])
            if (stage.phones[place] case final app?)
              Positioned.fill(
                key: ValueKey('place $place'),
                child: Center(
                  child: Transform.translate(
                    offset: Offset(
                      side * (410 * _scale * (1.09 + .9 * (1 - stage.spread))),
                      side == 0 ? 0 : height * .035,
                    ),
                    child: Transform.scale(
                      scale: side == 0 ? _scale : _scale * .9,
                      child: Phone(key: ValueKey(place), child: app),
                    ),
                  ),
                ),
              ),
          if (stage.finger.shown > 0)
            Positioned(
              left: stage.finger.at.dx - 34,
              top: stage.finger.at.dy - 34,
              child: IgnorePointer(
                child: Opacity(
                  opacity: stage.finger.shown,
                  child: Transform.scale(
                    scale: 1.35 - .35 * stage.finger.shown,
                    child: Container(
                      width: 68,
                      height: 68,
                      decoration: BoxDecoration(
                        color: const Color(0x66808090),
                        shape: BoxShape.circle,
                        border: Border.all(color: const Color(0xCCFFFFFF), width: 3),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    ),
  );
}

/// A plain colour crossed by the lane lines of a very large track.
class _Ground extends CustomPainter {
  _Ground(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..clipRect(Offset.zero & size)
      ..drawColor(color, BlendMode.src);
    final light = color.computeLuminance() > .5;
    final line = strokePaint(
      light ? const Color(0x73FFFFFF) : const Color(0x14FFFFFF),
      size.height / 300,
    );
    for (var lane = 0; lane < 5; lane++) {
      final inset = size.height * (.1 * lane - .12);
      canvas.drawPath(
        lapPath(
          Rect.fromLTRB(-size.width * .35, inset, size.width - inset * .5, size.height - inset),
        ),
        line,
      );
    }
  }

  @override
  bool shouldRepaint(_Ground old) => old.color != color;
}

class Phone extends StatelessWidget {
  const Phone({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(10),
    decoration: BoxDecoration(
      color: const Color(0xFF0E0C10),
      borderRadius: BorderRadius.circular(54),
      border: Border.all(color: const Color(0xFF3A363F), width: 1.5),
      boxShadow: const [
        BoxShadow(color: Color(0x33100C18), blurRadius: 40, offset: Offset(0, 18)),
      ],
    ),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(44),
      child: SizedBox(
        width: 390,
        height: 844,
        child: Stack(
          children: [
            MediaQuery(
              data: const MediaQueryData(
                size: Size(390, 844),
                padding: EdgeInsets.only(top: 40, bottom: 18),
              ),
              child: child,
            ),
            Align(
              alignment: Alignment.topCenter,
              child: Container(
                width: 13,
                height: 13,
                margin: const EdgeInsets.only(top: 14),
                decoration: const BoxDecoration(
                  color: Color(0xFF0E0C10),
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
