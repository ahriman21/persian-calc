/// مدل داده برای ذخیره هر رکورد از تاریخچه محاسبات
class CalculationRecord {
  final String expression;
  final String result;
  final DateTime timestamp;

  const CalculationRecord({
    required this.expression,
    required this.result,
    required this.timestamp,
  });
}
