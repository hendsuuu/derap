import 'package:material_ui/material_ui.dart';

/// Every colour the app uses, named by role.
///
/// Red is deliberately scarce: primary actions, today, the user's own
/// position and the training lane. Charts stay in graphite.
@immutable
class Palette extends ThemeExtension<Palette> {
  const Palette({
    required this.bg,
    required this.card,
    required this.ink,
    required this.ink2,
    required this.line,
    required this.fill,
    required this.park,
    required this.brand,
    required this.cta,
    required this.link,
    required this.accent,
    required this.strong,
    required this.icon,
    required this.graph,
    required this.bar,
    required this.move,
    required this.train,
    required this.sleep,
    required this.heart,
    required this.water,
    required this.waterButton,
    required this.food,
    required this.hero,
    required this.avatar,
    required this.lanes,
    required this.laneNumbers,
    required this.laneBed,
    required this.laneSelected,
    required this.session,
    required this.heat,
    required this.onHeatLow,
    required this.onHeatHigh,
    required this.sleepLong,
    required this.sleepShort,
    required this.stages,
    required this.zones,
  });

  final Color bg, card, ink, ink2, line, fill, park;

  /// Full-bleed splash red, and the red of primary buttons.
  final Color brand, cta;
  final Color link, accent, strong, icon, graph, bar;
  final Color move, train, sleep, heart, water, waterButton, food;
  final Color hero, avatar;

  /// Move, training and sleep lanes, inner to outer.
  final List<Color> lanes, laneNumbers;
  final Color laneBed, laneSelected;
  final Color session;

  /// Five steps of training load, light to heavy.
  final List<Color> heat;
  final Color onHeatLow, onHeatHigh;
  final Color sleepLong, sleepShort;

  /// Light, REM and deep sleep.
  final List<Color> stages;

  /// Heart rate zones 1 to 5.
  final List<Color> zones;

  /// Colours that do not change with the theme.
  static const onStrong = Color(0xFFFFFFFF);
  static const onSession2 = Color(0xFFBDB7C2);
  static const onBrand2 = Color(0xFFFFF1F0);
  static const lap = Color(0xFFF2404D);
  static const splashInk = Color(0xFF17141A);
  static const splashPink = Color(0xFFFFB5AD);

  static const light = Palette(
    bg: Color(0xFFF3F3F5),
    card: Color(0xFFFFFFFF),
    ink: Color(0xFF17141A),
    ink2: Color(0xFF5E5963),
    line: Color(0xFFE1E0E5),
    fill: Color(0xFFE8E7EB),
    park: Color(0xFFDEDDE3),
    brand: Color(0xFFD81E2C),
    cta: Color(0xFFD81E2C),
    link: Color(0xFFC21925),
    accent: Color(0xFFD81E2C),
    strong: Color(0xFF17141A),
    icon: Color(0xFF17141A),
    graph: Color(0xFF17141A),
    bar: Color(0xFF8F8B97),
    move: Color(0xFF17141A),
    train: Color(0xFFD81E2C),
    sleep: Color(0xFF5D6C93),
    heart: Color(0xFFB3246F),
    water: Color(0xFF0A8FC4),
    waterButton: Color(0xFF0B74A6),
    food: Color(0xFFB97800),
    hero: Color(0xFFFFFFFF),
    avatar: Color(0xFF17141A),
    lanes: [Color(0xFF17141A), Color(0xFFD81E2C), Color(0xFF8794B4)],
    laneNumbers: [Color(0xFFFFFFFF), Color(0xFFFFFFFF), Color(0xFF17141A)],
    laneBed: Color(0xFFEDECF0),
    laneSelected: Color(0xFFF1F0F3),
    session: Color(0xFF17141A),
    heat: [
      Color(0xFFD3D0D9),
      Color(0xFFB1ADB9),
      Color(0xFF8A8595),
      Color(0xFF4A4552),
      Color(0xFF17141A),
    ],
    onHeatLow: Color(0xFF17141A),
    onHeatHigh: Color(0xFFFFFFFF),
    sleepLong: Color(0xFF3E4B70),
    sleepShort: Color(0xFFB4BDD4),
    stages: [Color(0xFFB4BDD4), Color(0xFF7D8BB0), Color(0xFF3E4B70)],
    zones: [
      Color(0xFFF0BCD6),
      Color(0xFFDE84B0),
      Color(0xFFC44A88),
      Color(0xFF9A1E64),
      Color(0xFF5F0F3E),
    ],
  );

  static const dark = Palette(
    bg: Color(0xFF0E0C10),
    card: Color(0xFF1B181D),
    ink: Color(0xFFF4F1F5),
    ink2: Color(0xFFADA7B2),
    line: Color(0xFF2F2B33),
    fill: Color(0xFF29252D),
    park: Color(0xFF231F27),
    brand: Color(0xFFC42330),
    cta: Color(0xFFD92F3C),
    link: Color(0xFFFF8088),
    accent: Color(0xFFF2404D),
    strong: Color(0xFF38333D),
    icon: Color(0xFFF4F1F5),
    graph: Color(0xFFF4F1F5),
    bar: Color(0xFF6F6A78),
    move: Color(0xFFF4F1F5),
    train: Color(0xFFF2404D),
    sleep: Color(0xFF93A2CC),
    heart: Color(0xFFE0609F),
    water: Color(0xFF3FA9D9),
    waterButton: Color(0xFF1A6C94),
    food: Color(0xFFD09A30),
    hero: Color(0xFF1B181D),
    avatar: Color(0xFF38333D),
    lanes: [Color(0xFFF4F1F5), Color(0xFFF2404D), Color(0xFF7D8CB5)],
    laneNumbers: [Color(0xFF17141A), Color(0xFF17141A), Color(0xFF17141A)],
    laneBed: Color(0xFF2B272F),
    laneSelected: Color(0xFF2B272F),
    session: Color(0xFF0E0C10),
    heat: [
      Color(0xFF3B3641),
      Color(0xFF57515F),
      Color(0xFF756E7F),
      Color(0xFFB9B3C2),
      Color(0xFFF4F1F5),
    ],
    onHeatLow: Color(0xFFF4F1F5),
    onHeatHigh: Color(0xFF17141A),
    sleepLong: Color(0xFFBCC7E4),
    sleepShort: Color(0xFF4F5D86),
    stages: [Color(0xFFBCC7E4), Color(0xFF8493BD), Color(0xFF4F5D86)],
    zones: [
      Color(0xFF56243F),
      Color(0xFF85335E),
      Color(0xFFB4487F),
      Color(0xFFE0609F),
      Color(0xFFF7B4D3),
    ],
  );

  @override
  Palette copyWith() => this;

  /// Themes swap at the midpoint: chart colours have no useful in-between.
  @override
  Palette lerp(Palette? other, double t) => t < .5 ? this : other ?? this;
}

extension PaletteContext on BuildContext {
  Palette get palette => Theme.of(this).extension<Palette>()!;
}
