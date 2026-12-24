import 'package:calculator_05122025/data/gateways/url_launcher_link_gateway.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../mocks/mock_app_logger.dart';

void main() {
  const url = 'https://leankar.dev';

  for (final wasOpened in [true, false]) {
    test('repassa $wasOpened informado pela plataforma', () async {
      Uri? launchedUrl;
      final gateway = UrlLauncherLinkGateway(
        logger: MockAppLogger(),
        launch: (uri) async {
          launchedUrl = uri;
          return wasOpened;
        },
      );

      expect(await gateway.open(url), wasOpened);
      expect(launchedUrl, Uri.parse(url));
    });
  }

  test('falha da plataforma equivale a não abrir', () async {
    final gateway = UrlLauncherLinkGateway(
      logger: MockAppLogger(),
      launch: (_) async => throw PlatformException(code: 'erro'),
    );

    expect(await gateway.open(url), isFalse);
  });
}
