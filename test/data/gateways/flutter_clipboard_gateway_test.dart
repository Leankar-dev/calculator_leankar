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

  group('aviso de cópia do sistema', () {
    const channel = MethodChannel('leankar.dev/clipboard');

    tearDown(() => messenger.setMockMethodCallHandler(channel, null));

    for (final isShown in [true, false]) {
      test('repassa $isShown informado pela plataforma', () async {
        messenger.setMockMethodCallHandler(channel, (_) async => isShown);

        expect(await gateway.showsSystemCopyNotice(), isShown);
      });
    }

    test('plataforma sem o canal não mostra aviso', () async {
      expect(await gateway.showsSystemCopyNotice(), isFalse);
    });

    test('falha da plataforma equivale a não mostrar aviso', () async {
      messenger.setMockMethodCallHandler(
        channel,
        (_) async => throw PlatformException(code: 'erro'),
      );

      expect(await gateway.showsSystemCopyNotice(), isFalse);
    });
  });

  test('sem conteúdo devolve null', () async {
    expect(await gateway.readText(), isNull);
  });
}
