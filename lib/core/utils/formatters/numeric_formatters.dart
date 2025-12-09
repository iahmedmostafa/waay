import 'package:flutter/services.dart';

class ArabicToEnglishNumberFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    String newText = newValue.text;

    // Replace Arabic numerals with English numerals
    const english = '0123456789';
    const arabic = '٠١٢٣٤٥٦٧٨٩';

    for (int i = 0; i < arabic.length; i++) {
      newText = newText.replaceAll(arabic[i], english[i]);
    }

    if (newText != newValue.text) {
      return newValue.copyWith(
        text: newText,
        selection: TextSelection.collapsed(offset: newText.length),
      );
    }

    return newValue;
  }
}
