import 'package:calculator_05122025/presentation/shared/widgets/orientation_scope_widget.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final requests = <List<Object?>>[];

  setUp(() {
    requests.clear();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async {
          if (call.method == 'SystemChrome.setPreferredOrientations') {
            requests.add(call.arguments as List<Object?>);
          }
          return null;
        });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, null);
  });

  Future<void> pumpAt(WidgetTester tester, Size size) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      const OrientationScopeWidget(child: SizedBox.shrink()),
    );
    await tester.pump();
  }

  group('OrientationScopeWidget', () {
    testWidgets('trava em retrato no telefone', (tester) async {
      await pumpAt(tester, const Size(412, 915));

      expect(requests, [
        ['DeviceOrientation.portraitUp'],
      ]);
    });

    testWidgets('libera a rotação no tablet', (tester) async {
      await pumpAt(tester, const Size(800, 1280));

      expect(requests.single, hasLength(DeviceOrientation.values.length));
    });

    testWidgets('reavalia ao abrir um dobrável', (tester) async {
      await pumpAt(tester, const Size(412, 915));
      await pumpAt(tester, const Size(673, 841));

      expect(requests, hasLength(2));
      expect(requests.last, hasLength(DeviceOrientation.values.length));
    });

    testWidgets('não repete o pedido quando o tablet gira', (tester) async {
      await pumpAt(tester, const Size(800, 1280));
      await pumpAt(tester, const Size(1280, 800));

      expect(requests, hasLength(1));
    });

    testWidgets('espera a tela ter tamanho', (tester) async {
      await pumpAt(tester, Size.zero);

      expect(requests, isEmpty);
    });
  });
}
