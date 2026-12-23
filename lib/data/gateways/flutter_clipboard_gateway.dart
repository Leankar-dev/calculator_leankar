import 'package:calculator_05122025/domain/gateways/clipboard_gateway.dart';
import 'package:flutter/services.dart';

final class FlutterClipboardGateway implements ClipboardGateway {
  const FlutterClipboardGateway();

  @override
  Future<String?> readText() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    return data?.text;
  }

  @override
  Future<void> writeText(String text) =>
      Clipboard.setData(ClipboardData(text: text));
}
