import 'package:calculator_05122025/domain/gateways/clipboard_gateway.dart';
import 'package:flutter/services.dart';

final class FlutterClipboardGateway implements ClipboardGateway {
  const FlutterClipboardGateway();

  static const MethodChannel _channel = MethodChannel(
    'leankar.dev/clipboard',
  );

  @override
  Future<String?> readText() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    return data?.text;
  }

  @override
  Future<void> writeText(String text) =>
      Clipboard.setData(ClipboardData(text: text));

  @override
  Future<bool> showsSystemCopyNotice() async {
    try {
      return await _channel.invokeMethod<bool>('showsSystemCopyNotice') ??
          false;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }
}
