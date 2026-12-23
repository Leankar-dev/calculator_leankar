import 'package:calculator_05122025/domain/gateways/clipboard_gateway.dart';

class MockClipboardGateway implements ClipboardGateway {
  String? text = '';
  bool shouldFail = false;

  @override
  Future<String?> readText() async {
    if (shouldFail) throw StateError('área de transferência indisponível');
    return text;
  }

  @override
  Future<void> writeText(String text) async {
    if (shouldFail) throw StateError('área de transferência indisponível');
    this.text = text;
  }
}
