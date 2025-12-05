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
      return 'إسم المستخدم مطلوب';
    }

    // اسم ثنائي (عربي أو إنجليزي) بين كل كلمة 3-20 حرف
    const pattern =
        r"^[a-zA-Z\u0600-\u06FF]{2,20}\s[a-zA-Z\u0600-\u06FF]{3,20}$";

    final regex = RegExp(pattern);

    if (!regex.hasMatch(username.trim())) {
      return 'إسم المستخدم غير صالح';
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
