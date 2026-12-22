import 'package:material_ui/material_ui.dart';

import 'palette.dart';
import 'type.dart';

ThemeData derapTheme(Brightness brightness) {
  final p = brightness == Brightness.light ? Palette.light : Palette.dark;
  final body = Type.body(15, color: p.ink);
  const forward = FadeForwardsPageTransitionsBuilder();
  return ThemeData(
    brightness: brightness,
    colorScheme: ColorScheme.fromSeed(
      seedColor: p.brand,
      brightness: brightness,
      primary: p.cta,
      onPrimary: Palette.onStrong,
      surface: p.bg,
      onSurface: p.ink,
    ),
    scaffoldBackgroundColor: p.bg,
    fontFamily: 'HankenGrotesk',
    textTheme: TextTheme(bodyLarge: body, bodyMedium: body, bodySmall: body),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: p.strong,
      contentTextStyle: Type.body(14, color: Palette.onStrong),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
    pageTransitionsTheme: PageTransitionsTheme(
      builders: {
        ...const PageTransitionsTheme().builders,
        TargetPlatform.windows: forward,
        TargetPlatform.linux: forward,
      },
    ),
    extensions: [p],
  );
}
