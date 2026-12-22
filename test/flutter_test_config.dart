import 'dart:async';

import 'support.dart';

Future<void> testExecutable(FutureOr<void> Function() main) async {
  await loadFonts();
  await main();
}
