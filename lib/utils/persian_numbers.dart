/// توابع کمکی برای تبدیل اعداد انگلیسی به فارسی و قالب‌بندی خروجی
class PersianNumbers {
  static const List<String> _englishDigits = [
    '0', '1', '2', '3', '4', '5', '6', '7', '8', '9',
  ];

  static const List<String> _persianDigits = [
    '۰', '۱', '۲', '۳', '۴', '۵', '۶', '۷', '۸', '۹',
  ];

  /// تبدیل تمام ارقام یک رشته به ارقام فارسی
  static String toPersian(String input) {
    String output = input;
    for (int i = 0; i < _englishDigits.length; i++) {
      output = output.replaceAll(_englishDigits[i], _persianDigits[i]);
    }
    return output;
  }

  /// قالب‌بندی عدد اعشاری بدون صفرهای اضافه در انتهای اعشار
  static String formatDouble(double value) {
    if (value.isNaN || value.isInfinite) {
      return 'خطا';
    }
    // اگر عدد صحیح است، بدون اعشار نمایش بده
    if (value == value.roundToDouble()) {
      return value.toInt().toString();
    }
    // حداکثر ۶ رقم اعشار و حذف صفرهای اضافی انتهایی
    String text = value.toStringAsFixed(6);
    text = text.replaceFirst(RegExp(r'0+$'), '');
    text = text.replaceFirst(RegExp(r'\.$'), '');
    return text;
  }
}
