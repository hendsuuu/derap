import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import '../test/support.dart';

/// Writes a picture of every page.
///
///     flutter test tool/screenshots_test.dart --dart-define=out=docs/screens
///
/// Optional: `--dart-define=dark=true`, `width=360`, `height=844`, `scale=1.3`.
void main() {
  const out = String.fromEnvironment('out', defaultValue: 'docs/screens');
  const dark = bool.fromEnvironment('dark');
  const width = int.fromEnvironment('width', defaultValue: 390);
  const height = int.fromEnvironment('height', defaultValue: 844);
  final scale = double.parse(const String.fromEnvironment('scale', defaultValue: '1'));

  setUpAll(loadFonts);

  for (final MapEntry(key: name, value: page) in pages.entries) {
    testWidgets(name, (tester) async {
      await tester.openApp(
        page(),
        size: ui.Size(width.toDouble(), height.toDouble()),
        pixelRatio: 2,
        textScale: scale,
        dark: dark,
      );
      final layer = tester.binding.renderViews.first.debugLayer! as OffsetLayer;
      await tester.runAsync(() async {
        final image = await layer.toImage(ui.Offset.zero & tester.view.physicalSize);
        final png = await image.toByteData(format: ui.ImageByteFormat.png);
        File('$out/$name${dark ? '-gelap' : ''}.png')
          ..createSync(recursive: true)
          ..writeAsBytesSync(png!.buffer.asUint8List());
        image.dispose();
      });
    });
  }
}
