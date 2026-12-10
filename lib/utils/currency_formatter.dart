import 'package:flutter/services.dart';

String formatRupiah(BigInt amount) {
  final isNegative = amount.isNegative;
  final digits = amount.abs().toString();
  return 'Rp ${isNegative ? '-' : ''}${_formatThousands(digits)}';
}

class RupiahInputFormatter extends TextInputFormatter {
  static final _nonDigits = RegExp(r'[^0-9]');
  static final _digit = RegExp(r'[0-9]');

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text.replaceAll(_nonDigits, '');
    final formatted = _formatThousands(digits);
    final cursorOffset = newValue.selection.baseOffset;
    final digitsBeforeCursor = cursorOffset < 0
        ? digits.length
        : newValue.text
              .substring(0, cursorOffset.clamp(0, newValue.text.length).toInt())
              .replaceAll(_nonDigits, '')
              .length;

    var formattedOffset = 0;
    var countedDigits = 0;
    while (formattedOffset < formatted.length &&
        countedDigits < digitsBeforeCursor) {
      if (_digit.hasMatch(formatted[formattedOffset])) {
        countedDigits++;
      }
      formattedOffset++;
    }

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formattedOffset),
      composing: TextRange.empty,
    );
  }
}

String _formatThousands(String digits) {
  final result = StringBuffer();
  for (var index = 0; index < digits.length; index++) {
    if (index > 0 && (digits.length - index) % 3 == 0) {
      result.write('.');
    }
    result.write(digits[index]);
  }
  return result.toString();
}
