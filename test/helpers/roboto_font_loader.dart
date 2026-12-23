import 'dart:io';

import 'package:flutter/services.dart';

abstract final class RobotoFontLoader {
  static const List<String> _fontFiles = [
    'Roboto-Regular.ttf',
    'Roboto-Medium.ttf',
    'Roboto-Bold.ttf',
  ];

  static Future<void> load() async {
    final flutterRoot = Platform.environment['FLUTTER_ROOT'];
    final fontsPath = '$flutterRoot/bin/cache/artifacts/material_fonts';
    final loader = FontLoader('Roboto');
    for (final fontFile in _fontFiles) {
      final bytes = File('$fontsPath/$fontFile').readAsBytesSync();
      loader.addFont(Future.value(ByteData.sublistView(bytes)));
    }
    await loader.load();
  }
}
