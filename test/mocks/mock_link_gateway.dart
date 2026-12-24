import 'package:calculator_05122025/domain/gateways/link_gateway.dart';

class MockLinkGateway implements LinkGateway {
  final List<String> openedUrls = [];
  bool canOpen = true;

  @override
  Future<bool> open(String url) async {
    openedUrls.add(url);
    return canOpen;
  }
}
