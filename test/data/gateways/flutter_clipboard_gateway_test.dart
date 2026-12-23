import 'package:calculator_05122025/data/gateways/flutter_clipboard_gateway.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const gateway = FlutterClipboardGateway();
  final messenger =
      TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger;
  Map<Object?, Object?>? platformClipboard;

  setUp(() {
    platformClipboard = null;
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') {
        platformClipboard = call.arguments as Map<Object?, Object?>;
        return null;
      }
      return platformClipboard;
    });
  });

  tearDown(() {
    messenger.setMockMethodCallHandler(SystemChannels.platform, null);
  });

  test('lê de volta o texto escrito na plataforma', () async {
    await gateway.writeText('1250,5');

    expect(platformClipboard, {'text': '1250,5'});
    expect(await gateway.readText(), '1250,5');
  });

  test('sem conteúdo devolve null', () async {
    expect(await gateway.readText(), isNull);
  });
}
