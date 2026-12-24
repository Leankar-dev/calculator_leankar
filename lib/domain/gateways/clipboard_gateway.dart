abstract interface class ClipboardGateway {
  Future<String?> readText();

  Future<void> writeText(String text);

  Future<bool> showsSystemCopyNotice();
}
