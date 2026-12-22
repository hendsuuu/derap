import 'package:material_ui/material_ui.dart';

import 'screens/splash_page.dart';
import 'state/app_state.dart';
import 'theme/palette.dart';
import 'theme/theme.dart';

class DerapApp extends StatefulWidget {
  const DerapApp({super.key, this.home = const SplashPage()});

  /// Tests start on other pages.
  final Widget home;

  @override
  State<DerapApp> createState() => _DerapAppState();
}

class _DerapAppState extends State<DerapApp> {
  static final _light = derapTheme(Brightness.light);
  static final _dark = derapTheme(Brightness.dark);

  final _state = AppState();

  @override
  void dispose() {
    _state.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AppScope(
    state: _state,
    child: Builder(
      builder: (context) => MaterialApp(
        title: 'Derap',
        debugShowCheckedModeBanner: false,
        theme: _light,
        darkTheme: _dark,
        themeMode: AppScope.watch(context).dark ? ThemeMode.dark : ThemeMode.light,
        builder: _frame,
        home: widget.home,
      ),
    ),
  );

  /// Caps very large text, and keeps the phone layout on wide windows.
  static Widget _frame(BuildContext context, Widget? child) {
    final media = MediaQuery.of(context);
    return MediaQuery(
      data: media.copyWith(textScaler: media.textScaler.clamp(maxScaleFactor: 1.3)),
      child: ColoredBox(
        color: context.palette.fill,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: ClipRect(child: child),
          ),
        ),
      ),
    );
  }
}
