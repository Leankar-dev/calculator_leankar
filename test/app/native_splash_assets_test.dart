import 'dart:io';
import 'dart:typed_data';

import 'package:calculator_05122025/presentation/shared/constants/app_sizes.dart';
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

  for (final folder in ['drawable', 'drawable-v21']) {
    test('Android 7 a 11 centraliza o logo sem esticar em $folder', () {
      final background = File(
        '$resourcesPath/$folder/launch_background.xml',
      ).readAsStringSync();

      expect(
        background,
        contains('android:gravity="center" android:src="@drawable/splash"'),
      );
      expect(
        background,
        contains('android:gravity="fill" android:src="@drawable/background"'),
      );
    });
  }

  test('logo do Android 7 a 11 tem a largura inicial da splash animada', () {
    final file = File('$resourcesPath/drawable-mdpi/splash.png');
    final header = ByteData.sublistView(file.readAsBytesSync());

    expect(header.getUint32(pngWidthOffset), AppSizes.splashNativeLogoWidth);
  });
}
