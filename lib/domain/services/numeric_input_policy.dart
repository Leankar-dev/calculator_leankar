final class NumericInputPolicy {
  const NumericInputPolicy({this.maxDigits = _defaultMaxDigits});

  static const int _defaultMaxDigits = 15;

  static final RegExp _nonDigit = RegExp(r'\D');

  final int maxDigits;

  bool accepts({required String currentInput, required String character}) {
    final digits = '$currentInput$character'.replaceAll(_nonDigit, '');
    return digits.length <= maxDigits;
  }
}
