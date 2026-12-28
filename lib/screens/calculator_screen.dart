import 'package:flutter/material.dart';
import '../models/calculation_record.dart';
import '../utils/persian_numbers.dart';
import 'subscription_screen.dart';

/// صفحه اصلی ماشین حساب فارسی با محدودیت ۳ عملیات رایگان
class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key});

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  // حداکثر تعداد عملیات رایگان قبل از نیاز به اشتراک
  static const int _maxFreeOperations = 3;

  // وضعیت اشتراک و تعداد عملیات انجام‌شده
  int _operationsUsed = 0;
  bool _isSubscribed = false;

  // متغیرهای وضعیت ماشین حساب
  String _currentInput = '0';
  double? _firstOperand;
  String? _pendingOperator;
  bool _shouldResetInput = false;
  String _expressionPreview = '';
  String? _errorMessage;

  // تاریخچه محاسبات انجام‌شده
  final List<CalculationRecord> _history = [];

  int get _remainingOperations =>
      (_maxFreeOperations - _operationsUsed).clamp(0, _maxFreeOperations);

  bool get _canPerformOperation =>
      _isSubscribed || _operationsUsed < _maxFreeOperations;

  /// باز کردن صفحه خرید اشتراک
  Future<void> _openSubscriptionScreen() async {
    final bool? purchased = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => SubscriptionScreen(
          operationsUsed: _operationsUsed,
          maxFreeOperations: _maxFreeOperations,
        ),
      ),
    );

    if (purchased == true && mounted) {
      setState(() {
        _isSubscribed = true;
      });
      _showSnackBar(
        'اشتراک ویژه با موفقیت فعال شد! اکنون می‌توانید نامحدود محاسبه کنید.',
        isSuccess: true,
      );
    }
  }

  /// نمایش پیام فارسی در پایین صفحه
  void _showSnackBar(String message, {bool isSuccess = false}) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor:
            isSuccess ? const Color(0xFF008F6B) : const Color(0xFF2B324B),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  /// بررسی دسترسی قبل از انجام عملیات و هدایت به صفحه اشتراک در صورت اتمام سهمیه
  bool _ensureOperationAllowed() {
    if (_canPerformOperation) {
      return true;
    }
    _showLimitReachedDialog();
    return false;
  }

  /// نمایش دیالوگ اتمام ۳ عملیات رایگان
  void _showLimitReachedDialog() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: const Color(0xFF1A1D2B),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.lock_rounded, color: Color(0xFFFFC857)),
            SizedBox(width: 10),
            Expanded(
              child: Text(
                'محدودیت نسخه رایگان',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        content: const Text(
          'شما هر ۳ عملیات رایگان خود را انجام داده‌اید. برای انجام محاسبات بیشتر، باید اشتراک ویژه تهیه کنید.',
          style: TextStyle(height: 1.6, color: Color(0xFFD0D6E6)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('بستن'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              _openSubscriptionScreen();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF4F8CFF),
              foregroundColor: Colors.white,
            ),
            child: const Text('تهیه اشتراک'),
          ),
        ],
      ),
    );
  }

  /// وارد کردن رقم یا ممیز اعشار
  void _onDigitPressed(String digit) {
    setState(() {
      _errorMessage = null;

      if (_shouldResetInput) {
        _currentInput = digit == '.' ? '0.' : digit;
        _shouldResetInput = false;
        return;
      }

      if (digit == '.') {
        if (!_currentInput.contains('.')) {
          _currentInput = '$_currentInput.';
        }
        return;
      }

      if (_currentInput == '0') {
        _currentInput = digit;
      } else if (_currentInput.length < 14) {
        _currentInput = '$_currentInput$digit';
      }
    });
  }

  /// پاک کردن کل وضعیت فعلی ماشین حساب (دکمه C)
  void _onClearPressed() {
    setState(() {
      _currentInput = '0';
      _firstOperand = null;
      _pendingOperator = null;
      _shouldResetInput = false;
      _expressionPreview = '';
      _errorMessage = null;
    });
  }

  /// حذف آخرین رقم وارد شده (دکمه پاک کردن)
  void _onBackspacePressed() {
    setState(() {
      _errorMessage = null;
      if (_shouldResetInput) {
        _currentInput = '0';
        _shouldResetInput = false;
        return;
      }
      if (_currentInput.length <= 1 ||
          (_currentInput.length == 2 && _currentInput.startsWith('-'))) {
        _currentInput = '0';
      } else {
        _currentInput = _currentInput.substring(0, _currentInput.length - 1);
      }
    });
  }

  /// تغییر علامت مثبت/منفی عدد فعلی
  void _onToggleSignPressed() {
    setState(() {
      _errorMessage = null;
      if (_currentInput == '0') return;
      if (_currentInput.startsWith('-')) {
        _currentInput = _currentInput.substring(1);
      } else {
        _currentInput = '-$_currentInput';
      }
    });
  }

  /// محاسبه درصد عدد فعلی (مثلاً ۵۰٪ = ۰.۵)
  void _onPercentPressed() {
    if (!_ensureOperationAllowed()) return;

    final double? value = double.tryParse(_currentInput);
    if (value == null) return;

    final double result = value / 100.0;
    final String formatted = PersianNumbers.formatDouble(result);

    setState(() {
      _errorMessage = null;
      _expressionPreview = '$_currentInput %';
      _currentInput = formatted;
      _shouldResetInput = true;
      _recordOperation(expression: '$_expressionPreview =', result: formatted);
    });
  }

  /// انتخاب عملگر ریاضی (+، -، ×، ÷)
  void _onOperatorPressed(String operatorSymbol) {
    if (!_ensureOperationAllowed()) return;

    final double? currentVal = double.tryParse(_currentInput);
    if (currentVal == null) return;

    // اگر کاربر قبلاً عملگری انتخاب کرده و عدد دوم را هم وارد کرده، ابتدا آن را محاسبه کن
    if (_firstOperand != null && _pendingOperator != null && !_shouldResetInput) {
      final bool ok = _executePendingCalculation();
      if (!ok) return;
      // اگر با این محاسبه سهمیه رایگان تمام شد، اجازه شروع عملیات جدید نده
      if (!_canPerformOperation) {
        _pendingOperator = null;
        _firstOperand = null;
        return;
      }
    }

    setState(() {
      _errorMessage = null;
      _firstOperand = double.tryParse(_currentInput);
      _pendingOperator = operatorSymbol;
      _expressionPreview = '${_currentInput} $operatorSymbol';
      _shouldResetInput = true;
    });
  }

  /// فشردن دکمه مساوی (=)
  void _onEqualsPressed() {
    if (_firstOperand == null || _pendingOperator == null) {
      return;
    }
    if (!_ensureOperationAllowed()) return;

    _executePendingCalculation();
  }

  /// اجرای محاسبه ریاضی بین عملوند اول و دوم
  bool _executePendingCalculation() {
    final double? secondOperand = double.tryParse(_currentInput);
    if (_firstOperand == null ||
        _pendingOperator == null ||
        secondOperand == null) {
      return false;
    }

    double result;
    switch (_pendingOperator) {
      case '+':
        result = _firstOperand! + secondOperand;
        break;
      case '-':
        result = _firstOperand! - secondOperand;
        break;
      case '×':
        result = _firstOperand! * secondOperand;
        break;
      case '÷':
        if (secondOperand == 0) {
          setState(() {
            _errorMessage = 'تقسیم بر صفر مجاز نیست!';
            _shouldResetInput = true;
          });
          return false;
        }
        result = _firstOperand! / secondOperand;
        break;
      default:
        return false;
    }

    final String firstText = PersianNumbers.formatDouble(_firstOperand!);
    final String secondText = PersianNumbers.formatDouble(secondOperand);
    final String resultText = PersianNumbers.formatDouble(result);
    final String expression = '$firstText $_pendingOperator $secondText =';

    setState(() {
      _errorMessage = null;
      _expressionPreview = expression;
      _currentInput = resultText;
      _firstOperand = null;
      _pendingOperator = null;
      _shouldResetInput = true;
      _recordOperation(expression: expression, result: resultText);
    });

    return true;
  }

  /// ثبت عملیات در تاریخچه و افزایش شمارنده عملیات رایگان
  void _recordOperation({required String expression, required String result}) {
    _history.insert(
      0,
      CalculationRecord(
        expression: expression,
        result: result,
        timestamp: DateTime.now(),
      ),
    );
    if (_history.length > 20) {
      _history.removeLast();
    }

    if (!_isSubscribed) {
      _operationsUsed++;
      if (_operationsUsed == _maxFreeOperations) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            _showSnackBar(
              'آخرین عملیات رایگان شما انجام شد. برای ادامه اشتراک تهیه کنید.',
            );
          }
        });
      }
    }
  }

  /// بازنشانی وضعیت برنامه برای تست دوباره در ارائه دانشگاهی
  void _resetDemoState() {
    setState(() {
      _operationsUsed = 0;
      _isSubscribed = false;
      _history.clear();
    });
    _onClearPressed();
    _showSnackBar('حالت آزمایشی بازنشانی شد (۳ عملیات رایگان جدید).');
  }

  /// نمایش برگه تاریخچه محاسبات
  void _showHistorySheet() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFF161822),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'تاریخچه محاسبات',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 16),
                if (_history.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 28),
                    child: Text(
                      'هنوز هیچ محاسبه‌ای انجام نشده است.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Color(0xFF8C98B8)),
                    ),
                  )
                else
                  Flexible(
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: _history.length,
                      separatorBuilder: (_, __) =>
                          const Divider(color: Color(0xFF282C3D)),
                      itemBuilder: (_, index) {
                        final item = _history[index];
                        return ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(
                            PersianNumbers.toPersian(item.expression),
                            textDirection: TextDirection.ltr,
                            textAlign: TextAlign.right,
                            style: const TextStyle(
                              fontSize: 14,
                              color: Color(0xFF9BA6C4),
                            ),
                          ),
                          subtitle: Text(
                            PersianNumbers.toPersian(item.result),
                            textDirection: TextDirection.ltr,
                            textAlign: TextAlign.right,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('ماشین حساب فارسی'),
        leading: IconButton(
          icon: const Icon(Icons.history_rounded),
          tooltip: 'تاریخچه محاسبات',
          onPressed: _showHistorySheet,
        ),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert_rounded),
            onSelected: (value) {
              if (value == 'subscribe') {
                _openSubscriptionScreen();
              } else if (value == 'reset') {
                _resetDemoState();
              }
            },
            itemBuilder: (_) => const [
              PopupMenuItem(
                value: 'subscribe',
                child: Text('صفحه اشتراک ویژه'),
              ),
              PopupMenuItem(
                value: 'reset',
                child: Text('بازنشانی حالت نمایشی'),
              ),
            ],
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // نوار وضعیت عملیات رایگان یا اشتراک ویژه
            _buildStatusBanner(),

            // بخش نمایشگر عبارت و عدد خروجی
            Expanded(
              flex: 3,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 16,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (_errorMessage != null)
                      Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF3A1B24),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          _errorMessage!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Color(0xFFFF7A90),
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    // نمایش عبارت قبلی به صورت چپ‌به‌راست برای خوانایی ریاضی
                    Text(
                      PersianNumbers.toPersian(_expressionPreview),
                      textDirection: TextDirection.ltr,
                      textAlign: TextAlign.left,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 20,
                        color: Color(0xFF8C98B8),
                      ),
                    ),
                    const SizedBox(height: 8),
                    // نمایش عدد اصلی نتیجه/ورودی
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        PersianNumbers.toPersian(_currentInput),
                        textDirection: TextDirection.ltr,
                        style: const TextStyle(
                          fontSize: 54,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // صفحه کلید ماشین حساب (چپ‌به‌راست برای چیدمان استاندارد اعداد)
            Expanded(
              flex: 5,
              child: Directionality(
                textDirection: TextDirection.ltr,
                child: Container(
                  padding: const EdgeInsets.fromLTRB(14, 14, 14, 18),
                  decoration: const BoxDecoration(
                    color: Color(0xFF161822),
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(28),
                    ),
                  ),
                  child: Column(
                    children: [
                      _buildButtonRow([
                        _CalcBtn('C', _BtnType.utility, _onClearPressed),
                        _CalcBtn('+/-', _BtnType.utility, _onToggleSignPressed),
                        _CalcBtn('%', _BtnType.utility, _onPercentPressed),
                        _CalcBtn('÷', _BtnType.operator,
                            () => _onOperatorPressed('÷')),
                      ]),
                      _buildButtonRow([
                        _CalcBtn('۷', _BtnType.number,
                            () => _onDigitPressed('7')),
                        _CalcBtn('۸', _BtnType.number,
                            () => _onDigitPressed('8')),
                        _CalcBtn('۹', _BtnType.number,
                            () => _onDigitPressed('9')),
                        _CalcBtn('×', _BtnType.operator,
                            () => _onOperatorPressed('×')),
                      ]),
                      _buildButtonRow([
                        _CalcBtn('۴', _BtnType.number,
                            () => _onDigitPressed('4')),
                        _CalcBtn('۵', _BtnType.number,
                            () => _onDigitPressed('5')),
                        _CalcBtn('۶', _BtnType.number,
                            () => _onDigitPressed('6')),
                        _CalcBtn('-', _BtnType.operator,
                            () => _onOperatorPressed('-')),
                      ]),
                      _buildButtonRow([
                        _CalcBtn('۱', _BtnType.number,
                            () => _onDigitPressed('1')),
                        _CalcBtn('۲', _BtnType.number,
                            () => _onDigitPressed('2')),
                        _CalcBtn('۳', _BtnType.number,
                            () => _onDigitPressed('3')),
                        _CalcBtn('+', _BtnType.operator,
                            () => _onOperatorPressed('+')),
                      ]),
                      _buildButtonRow([
                        _CalcBtn('⌫', _BtnType.utility, _onBackspacePressed),
                        _CalcBtn('۰', _BtnType.number,
                            () => _onDigitPressed('0')),
                        _CalcBtn('.', _BtnType.number,
                            () => _onDigitPressed('.')),
                        _CalcBtn('=', _BtnType.equals, _onEqualsPressed),
                      ]),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusBanner() {
    final bool limitReached = !_canPerformOperation;

    return GestureDetector(
      onTap: _isSubscribed ? null : _openSubscriptionScreen,
      child: Container(
        margin: const EdgeInsets.fromLTRB(16, 8, 16, 4),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: _isSubscribed
              ? const Color(0xFF103128)
              : limitReached
                  ? const Color(0xFF3A1B24)
                  : const Color(0xFF1C2338),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: _isSubscribed
                ? const Color(0xFF00C896)
                : limitReached
                    ? const Color(0xFFFF5C75)
                    : const Color(0xFF33436E),
          ),
        ),
        child: Row(
          children: [
            Icon(
              _isSubscribed
                  ? Icons.verified_rounded
                  : limitReached
                      ? Icons.lock_rounded
                      : Icons.bolt_rounded,
              color: _isSubscribed
                  ? const Color(0xFF00C896)
                  : limitReached
                      ? const Color(0xFFFF7A90)
                      : const Color(0xFFFFC857),
              size: 20,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                _isSubscribed
                    ? 'اشتراک ویژه فعال است (محاسبه نامحدود)'
                    : limitReached
                        ? 'سهمیه ۳ عملیات رایگان تمام شد — برای ادامه اشتراک بخرید'
                        : 'عملیات رایگان باقی‌مانده: ${PersianNumbers.toPersian(_remainingOperations.toString())} از ${PersianNumbers.toPersian(_maxFreeOperations.toString())}',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
            if (!_isSubscribed)
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF4F8CFF),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Text(
                  'خرید اشتراک',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildButtonRow(List<_CalcBtn> buttons) {
    return Expanded(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: buttons.map((btn) {
          return Expanded(
            child: Padding(
              padding: const EdgeInsets.all(5),
              child: _buildCalcButton(btn),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildCalcButton(_CalcBtn btn) {
    Color bgColor;
    Color fgColor;

    switch (btn.type) {
      case _BtnType.number:
        bgColor = const Color(0xFF222636);
        fgColor = Colors.white;
        break;
      case _BtnType.utility:
        bgColor = const Color(0xFF2D3248);
        fgColor = const Color(0xFF9FB4FF);
        break;
      case _BtnType.operator:
        bgColor = const Color(0xFF293B6B);
        fgColor = const Color(0xFF7CA9FF);
        break;
      case _BtnType.equals:
        bgColor = const Color(0xFF00C896);
        fgColor = const Color(0xFF081C15);
        break;
    }

    return Material(
      color: bgColor,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: btn.onTap,
        child: Center(
          child: Text(
            btn.label,
            style: TextStyle(
              fontSize: btn.label == '+/-' ? 19 : 24,
              fontWeight: FontWeight.bold,
              color: fgColor,
            ),
          ),
        ),
      ),
    );
  }
}

enum _BtnType { number, utility, operator, equals }

class _CalcBtn {
  final String label;
  final _BtnType type;
  final VoidCallback onTap;

  const _CalcBtn(this.label, this.type, this.onTap);
}
