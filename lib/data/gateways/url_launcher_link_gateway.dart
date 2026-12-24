import 'package:calculator_05122025/domain/gateways/app_logger.dart';
import 'package:calculator_05122025/domain/gateways/link_gateway.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

typedef ExternalUrlLauncher = Future<bool> Function(Uri url);

final class UrlLauncherLinkGateway implements LinkGateway {
  const UrlLauncherLinkGateway({
    required this._logger,
    this._launch = _launchInBrowser,
  });

  static const String _logTag = 'UrlLauncherLinkGateway';

  final AppLogger _logger;
  final ExternalUrlLauncher _launch;

  static Future<bool> _launchInBrowser(Uri url) =>
      launchUrl(url, mode: LaunchMode.externalApplication);

  @override
  Future<bool> open(String url) async {
    try {
      return await _launch(Uri.parse(url));
    } on PlatformException catch (e, stackTrace) {
      _logger.error(
        'Erro ao abrir link',
        tag: _logTag,
        error: e,
        stackTrace: stackTrace,
      );
      return false;
    }
  }
}
