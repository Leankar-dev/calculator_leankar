import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';

void main() {
  const resourcesPath = 'android/app/src/main/res';
  const densities = ['mdpi', 'hdpi', 'xhdpi', 'xxhdpi', 'xxxhdpi'];
  const pngWidthOffset = 16;
  const pngHeightOffset = 20;

  for (final prefix in ['drawable', 'drawable-night']) {
    for (final density in densities) {
      test('ícone da splash do Android 12+ é quadrado em $prefix-$density', () {
        final file = File(
          '$resourcesPath/$prefix-$density/android12splash.png',
        );
        final header = ByteData.sublistView(file.readAsBytesSync());

        expect(
          header.getUint32(pngWidthOffset),
          header.getUint32(pngHeightOffset),
        );
      });
    }
  }
}
