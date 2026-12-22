/// Line icons drawn for Derap on a 24 x 24 grid, stored as SVG path data.
class IconShape {
  const IconShape(this.strokes, [this.solids = const []]);

  /// Paths that are only outlined.
  final List<String> strokes;

  /// Paths that are filled as well as outlined.
  final List<String> solids;
}

abstract final class AppIcons {
  static const home = IconShape([
    'M3 10.5 12 3l9 7.5V20a1 1 0 0 1-1 1h-5v-7H9v7H4a1 1 0 0 1-1-1z',
  ]);
  static const activity = IconShape([
    'M6 4h12a3 3 0 0 1 3 3v11a3 3 0 0 1 -3 3h-12a3 3 0 0 1 -3 -3v-11a3 3 0 0 1 3 -3z',
    'M8 2v4M16 2v4M3 10h18M8 15h3',
  ]);
  static const chart = IconShape(['M3 21h18M6.5 17v-5M12 17V5M17.5 17V9']);
  static const profile = IconShape([
    'M8 8a4 4 0 1 0 8 0a4 4 0 1 0 -8 0z',
    'M4 21a8 8 0 0 1 16 0',
  ]);
  static const play = IconShape([], ['M7 4.5v15l12-7.5z']);
  static const bell = IconShape([
    'M6 8a6 6 0 0 1 12 0c0 7 3 9 3 9H3s3-2 3-9M10.3 21a2 2 0 0 0 3.4 0',
  ]);
  static const heart = IconShape([
    'M19 14c1.5-1.5 3-3.2 3-5.5A5.5 5.5 0 0 0 16.5 3c-1.76 0-3 .5-4.5 2-1.5-1.5-2.74-2-4.5-2A5.5 5.5 0 0 0 2 8.5c0 2.3 1.5 4 3 5.5l7 7z',
  ]);
  static const moon = IconShape(['M12 3a6 6 0 0 0 9 9 9 9 0 1 1-9-9z']);
  static const water = IconShape([
    'M12 22a7 7 0 0 0 7-7c0-2-1-3.9-3-5.5S12.5 5.5 12 3c-.5 2.5-2 4.9-4 6.5S5 13 5 15a7 7 0 0 0 7 7z',
  ]);
  static const meal = IconShape([
    'M3 2v7a2 2 0 0 0 2 2h4a2 2 0 0 0 2-2V2M7 2v20M21 15V2a5 5 0 0 0-5 5v6a2 2 0 0 0 2 2h3zm0 0v7',
  ]);
  static const back = IconShape(['m15 18-6-6 6-6']);
  static const forward = IconShape(['m9 18 6-6-6-6']);
  static const plus = IconShape(['M12 5v14M5 12h14']);
  static const minus = IconShape(['M5 12h14']);
  static const check = IconShape(['M20 6 9 17l-5-5']);
  static const pause = IconShape([], [
    'M7 4.5h2a1 1 0 0 1 1 1v13a1 1 0 0 1 -1 1h-2a1 1 0 0 1 -1 -1v-13a1 1 0 0 1 1 -1z',
    'M15 4.5h2a1 1 0 0 1 1 1v13a1 1 0 0 1 -1 1h-2a1 1 0 0 1 -1 -1v-13a1 1 0 0 1 1 -1z',
  ]);
  static const stop = IconShape([], [
    'M8 6h8a2 2 0 0 1 2 2v8a2 2 0 0 1 -2 2h-8a2 2 0 0 1 -2 -2v-8a2 2 0 0 1 2 -2z',
  ]);
  static const lock = IconShape([
    'M6 11h12a2 2 0 0 1 2 2v6a2 2 0 0 1 -2 2h-12a2 2 0 0 1 -2 -2v-6a2 2 0 0 1 2 -2z',
    'M8 11V7a4 4 0 0 1 8 0v4',
  ]);
  static const pin = IconShape([
    'M20 10c0 6-8 12-8 12s-8-6-8-12a8 8 0 0 1 16 0z',
    'M9 10a3 3 0 1 0 6 0a3 3 0 1 0 -6 0z',
  ]);
  static const watch = IconShape([
    'M6 12a6 6 0 1 0 12 0a6 6 0 1 0 -12 0z',
    'M12 9.5V12l1.5 1M8 7.5l.8-4A2 2 0 0 1 10.7 2h2.6a2 2 0 0 1 1.9 1.5l.8 4M8 16.5l.8 4a2 2 0 0 0 1.9 1.5h2.6a2 2 0 0 0 1.9-1.5l.8-4',
  ]);
  static const scale = IconShape([
    'M7 3h10a4 4 0 0 1 4 4v10a4 4 0 0 1 -4 4h-10a4 4 0 0 1 -4 -4v-10a4 4 0 0 1 4 -4z',
    'M7.5 9a6.4 6.4 0 0 1 9 0L14 12h-4z',
  ]);
  static const calendar = IconShape([
    'M6 4h12a3 3 0 0 1 3 3v11a3 3 0 0 1 -3 3h-12a3 3 0 0 1 -3 -3v-11a3 3 0 0 1 3 -3z',
    'M8 2v4M16 2v4M3 10h18',
  ]);
  static const trophy = IconShape([
    'M6 9H4.5a2.5 2.5 0 0 1 0-5H6M18 9h1.5a2.5 2.5 0 0 0 0-5H18M6 2h12v7a6 6 0 0 1-12 0zM12 15v4M7 22h10M9 19h6',
  ]);
  static const share = IconShape([
    'M12 15V3M7.5 7.5 12 3l4.5 4.5M4 13v6a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2v-6',
  ]);
  static const ruler = IconShape([
    'M4 7h16a2 2 0 0 1 2 2v6a2 2 0 0 1 -2 2h-16a2 2 0 0 1 -2 -2v-6a2 2 0 0 1 2 -2z',
    'M7 7v4M12 7v5M17 7v4',
  ]);
  static const shield = IconShape(['M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10z']);
  static const run = IconShape([
    'M13 4a2 2 0 1 0 4 0a2 2 0 1 0 -4 0z',
    'M5 11.5 8.5 7.5l4.5 1-2.5 5 3.5 3-1 5M9.8 14.5 7.5 18H4M13 8.5l2 3.5h4',
  ]);
  static const bike = IconShape([
    'M15 17.5a3.5 3.5 0 1 0 7 0a3.5 3.5 0 1 0 -7 0z',
    'M2 17.5a3.5 3.5 0 1 0 7 0a3.5 3.5 0 1 0 -7 0z',
    'M14 5a1 1 0 1 0 2 0a1 1 0 1 0 -2 0z',
    'M12 17.5V14l-3-3 4-3 2 3h2',
  ]);
  static const gym = IconShape(['M6.5 6v12M17.5 6v12M3 9v6M21 9v6M6.5 12h11']);
  static const swim = IconShape([
    'M2 7c2.5 0 2.5 2 5 2s2.5-2 5-2 2.5 2 5 2 2.5-2 5-2M2 13c2.5 0 2.5 2 5 2s2.5-2 5-2 2.5 2 5 2 2.5-2 5-2M2 19c2.5 0 2.5 2 5 2s2.5-2 5-2 2.5 2 5 2 2.5-2 5-2',
  ]);
  static const badminton = IconShape([
    'm6 14 4 4-1.3 1.3a2.83 2.83 0 0 1-4-4zM6 14 12.5 3M10 18l11-6.5M8 16l9-9M12.5 3c3.5.5 8 5 8.5 8.5M9.3 8.5c2.7.7 5.5 3.5 6.2 6.2',
  ]);
  static const yoga = IconShape([
    'M10 4a2 2 0 1 0 4 0a2 2 0 1 0 -4 0z',
    'M12 8v7M12 9.5 7 14M12 9.5l5 4.5M4 20c3 0 6-1.5 8-5 2 3.5 5 5 8 5',
  ]);
}
