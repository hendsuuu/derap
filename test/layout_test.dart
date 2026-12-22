import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support.dart';

/// An overflow is an error in Flutter tests, so opening a page is the check.
void main() {
  for (final MapEntry(key: name, value: page) in pages.entries) {
    group(name, () {
      for (final width in const [320.0, 360.0, 390.0, 430.0]) {
        for (final scale in const [1.0, 1.3, 2.0]) {
          testWidgets('$width wide, text x$scale', (tester) async {
            // Tall enough for lists to build every child.
            await tester.openApp(page(), size: Size(width, 3000), textScale: scale);
          });
        }
      }

      testWidgets('short screen, dark', (tester) async {
        await tester.openApp(page(), size: const Size(360, 600), dark: true);
      });

      testWidgets('tablet', (tester) async {
        await tester.openApp(page(), size: const Size(1100, 800));
      });

      testWidgets('buttons are named and large enough', (tester) async {
        final semantics = tester.ensureSemantics();
        await tester.openApp(page(), size: const Size(390, 3000));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
        semantics.dispose();
      });
    });
  }
}
