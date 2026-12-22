import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';

void main() {
  LicenseRegistry.addLicense(() async* {
    for (final font in const ['SairaCondensed', 'HankenGrotesk']) {
      final text = await rootBundle.loadString('assets/fonts/$font-OFL.txt');
      yield LicenseEntryWithLineBreaks([font], text);
    }
  });
  runApp(const DerapApp());
}
