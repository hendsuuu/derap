import 'package:material_ui/material_ui.dart';

import '../theme/icons.dart';
import '../theme/palette.dart';
import '../theme/type.dart';
import '../widgets/app_icon.dart';
import '../widgets/common.dart';
import '../widgets/pressable.dart';
import 'activity_list_page.dart';
import 'analytics_page.dart';
import 'home_page.dart';
import 'profile_page.dart';
import 'start_page.dart';

enum AppTab { home, activity, analytics, profile }

/// The four tabs and the start button between them.
class Shell extends StatefulWidget {
  const Shell({super.key, this.initial = AppTab.home});

  final AppTab initial;

  @override
  State<Shell> createState() => ShellState();
}

class ShellState extends State<Shell> {
  late AppTab _tab = widget.initial;

  /// Tabs are built on first visit, so their charts draw when first seen.
  late final Set<AppTab> _visited = {_tab};

  void show(AppTab tab) => setState(() {
    _tab = tab;
    _visited.add(tab);
  });

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: _tab == AppTab.home,
    onPopInvokedWithResult: (popped, _) {
      if (!popped) show(AppTab.home);
    },
    child: StatusBar(
      child: Scaffold(
        body: IndexedStack(
          index: _tab.index,
          children: [
            for (final tab in AppTab.values)
              if (_visited.contains(tab))
                switch (tab) {
                  AppTab.home => HomePage(onShowTab: show),
                  AppTab.activity => const ActivityListPage(),
                  AppTab.analytics => const AnalyticsPage(),
                  AppTab.profile => const ProfilePage(),
                }
              else
                const SizedBox.shrink(),
          ],
        ),
        bottomNavigationBar: _NavBar(current: _tab, onSelect: show),
      ),
    ),
  );
}

class _NavBar extends StatelessWidget {
  const _NavBar({required this.current, required this.onSelect});

  final AppTab current;
  final ValueChanged<AppTab> onSelect;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final bottom = bottomInset(context);

    Widget item(AppTab tab, IconShape icon, String name) {
      final on = tab == current;
      final color = on ? p.link : p.ink2;
      return Expanded(
        child: Pressable(
          onTap: () => onSelect(tab),
          selected: on,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 52),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              spacing: 4,
              children: [
                AppIcon(icon, size: 23, stroke: on ? 2.1 : 1.7, color: color),
                Text(
                  name,
                  maxLines: 1,
                  textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.15),
                  style: Type.body(12, weight: on ? 700 : 400, color: color),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return DecoratedBox(
      decoration: BoxDecoration(
        color: p.card,
        border: Border(top: BorderSide(color: p.line)),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(8, 8, 8, bottom > 0 ? bottom : 12),
        child: Row(
          children: [
            item(AppTab.home, AppIcons.home, 'Beranda'),
            item(AppTab.activity, AppIcons.activity, 'Aktivitas'),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: StartButton(
                label: 'Mulai latihan',
                width: 72,
                onTap: () => context.open(const StartPage()),
              ),
            ),
            item(AppTab.analytics, AppIcons.chart, 'Analitik'),
            item(AppTab.profile, AppIcons.profile, 'Profil'),
          ],
        ),
      ),
    );
  }
}
