import 'package:intl/intl.dart';

/// VALIDATION CLASS
class Validator {
  /// Empty Text Validation
  static String? validateEmptyText(String? fieldName, String? value) {
    if (value == null || value.isEmpty) {
      return '$fieldName is required.';
    }

    return null;
  }
  /// Username Validation
  static String? validateUsername(String? username) {
    if (username == null || username.isEmpty) {
      return 'إسم المستخدم مطلوب ';
    }

    // Define a regular expression pattern for the username.
    const pattern = r"^[a-zA-Z\u0600-\u06FF0-9_-]{3,20}$";

    // Create a RegExp instance from the pattern.
    final regex = RegExp(pattern);

    // Use the hasMatch method to check if the username matches the pattern.
    bool isValid = regex.hasMatch(username);

    // Check if the username doesn't start or end with an underscore or hyphen.
    if (isValid) {
      isValid = !username.startsWith('_') && !username.startsWith('-') && !username.endsWith('_') && !username.endsWith('-');
    }

    if (!isValid) {
      return 'إسم المستخدم غير صالح.';
    }

    return null;
  }

  /// National ID Validation
  static String? validateNationalID(String? id) {
    if (id == null || id.isEmpty) {
      return 'الرقم القومي مطلوب';
    }

    // لازم يكون 14 رقم فقط
    const pattern = r"^[0-9]{14}$";
    final regex = RegExp(pattern);

    if (!regex.hasMatch(id)) {
      return 'الرقم القومي غير صالح، يجب أن يكون 14 رقم.';
    }

    // التحقق من أول رقم (2 للقرن 1900 و 3 للقرن 2000)
    if (id[0] != '2' && id[0] != '3') {
      return 'الرقم القومي غير صالح (خطأ في رقم القرن).';
    }

    // التحقق من الشهر
    int month = int.parse(id.substring(3, 5));
    if (month < 1 || month > 12) {
      return 'الرقم القومي غير صالح (خطأ في الشهر).';
    }

    // التحقق من اليوم
    int day = int.parse(id.substring(5, 7));
    if (day < 1 || day > 31) {
      return 'الرقم القومي غير صالح (خطأ في يوم الميلاد).';
    }

    return null; // كله تمام
  }

  // Add more custom validators as needed for your specific requirements.
}
