import 'package:flutter/material.dart';
import '../models/subscription_plan.dart';

/// صفحه خرید اشتراک (نسخه آزمایشی بدون درگاه پرداخت واقعی)
class SubscriptionScreen extends StatefulWidget {
  final int operationsUsed;
  final int maxFreeOperations;

  const SubscriptionScreen({
    super.key,
    required this.operationsUsed,
    required this.maxFreeOperations,
  });

  @override
  State<SubscriptionScreen> createState() => _SubscriptionScreenState();
}

class _SubscriptionScreenState extends State<SubscriptionScreen> {
  String _selectedPlanId = 'quarterly';
  bool _isProcessing = false;

  Future<void> _simulatePurchase() async {
    setState(() {
      _isProcessing = true;
    });

    // شبیه‌سازی زمان اتصال به درگاه پرداخت
    await Future.delayed(const Duration(milliseconds: 1400));

    if (!mounted) return;

    setState(() {
      _isProcessing = false;
    });

    // بازگشت به صفحه ماشین حساب با نتیجه موفقیت‌آمیز (true)
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final bool limitReached = widget.operationsUsed >= widget.maxFreeOperations;

    return Scaffold(
      appBar: AppBar(
        title: const Text('تهیه اشتراک ویژه'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // کارت بالای صفحه برای توضیح وضعیت کاربر
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF2B3A67), Color(0xFF1D243B)],
                    begin: Alignment.topRight,
                    end: Alignment.bottomLeft,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFF4F8CFF), width: 1.2),
                ),
                child: Column(
                  children: [
                    const Icon(
                      Icons.workspace_premium_rounded,
                      size: 52,
                      color: Color(0xFFFFC857),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      limitReached
                          ? 'سقف عملیات رایگان شما تمام شد!'
                          : 'ارتقا به نسخه نامحدود',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      limitReached
                          ? 'شما از هر ۳ عملیات رایگان خود استفاده کرده‌اید. برای ادامه محاسبات نامحدود، یکی از اشتراک‌های زیر را انتخاب کنید.'
                          : 'با تهیه اشتراک ویژه می‌توانید بدون محدودیت و به‌صورت نامحدود از تمام امکانات ماشین حساب استفاده کنید.',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 14,
                        height: 1.6,
                        color: Color(0xFFD0D6E6),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 22),

              // لیست ویژگی‌های نسخه ویژه
              const Text(
                'امکانات نسخه ویژه:',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 10),
              _buildFeatureRow('انجام نامحدود عملیات ریاضی بدون محدودیت تعداد'),
              _buildFeatureRow('دسترسی کامل به محاسبه درصد و تغییر علامت'),
              _buildFeatureRow('ذخیره و مشاهده تاریخچه محاسبات اخیر'),

              const SizedBox(height: 22),

              // لیست طرح‌های اشتراک
              const Text(
                'انتخاب طرح اشتراک:',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 12),

              ...SubscriptionPlan.defaultPlans.map(_buildPlanCard),

              const SizedBox(height: 16),

              // یادداشت شفاف برای نسخه آزمایشی دانشگاهی
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF1A1D2B),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFF2D3248)),
                ),
                child: const Row(
                  children: [
                    Icon(
                      Icons.info_outline_rounded,
                      color: Color(0xFF8C98B8),
                      size: 20,
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'نسخه آزمایشی: درگاه پرداخت واقعی متصل نیست و با زدن دکمه زیر اشتراک به‌صورت نمایشی فعال می‌شود.',
                        style: TextStyle(
                          fontSize: 12,
                          height: 1.5,
                          color: Color(0xFF9BA6C4),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // دکمه خرید آزمایشی
              SizedBox(
                height: 54,
                child: ElevatedButton(
                  onPressed: _isProcessing ? null : _simulatePurchase,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF00C896),
                    foregroundColor: const Color(0xFF081C15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: _isProcessing
                      ? const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                color: Color(0xFF081C15),
                              ),
                            ),
                            SizedBox(width: 12),
                            Text(
                              'در حال فعال‌سازی اشتراک آزمایشی...',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        )
                      : const Text(
                          'خرید و فعال‌سازی اشتراک (آزمایشی)',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFeatureRow(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          const Icon(
            Icons.check_circle_rounded,
            color: Color(0xFF00C896),
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 14,
                color: Color(0xFFD0D6E6),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlanCard(SubscriptionPlan plan) {
    final bool isSelected = _selectedPlanId == plan.id;

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedPlanId = plan.id;
        });
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected
              ? const Color(0xFF1D2948)
              : const Color(0xFF161822),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected
                ? const Color(0xFF4F8CFF)
                : const Color(0xFF282C3D),
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              isSelected
                  ? Icons.radio_button_checked_rounded
                  : Icons.radio_button_off_rounded,
              color: isSelected
                  ? const Color(0xFF4F8CFF)
                  : const Color(0xFF6B728E),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        plan.title,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      if (plan.badge.isNotEmpty) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: plan.isPopular
                                ? const Color(0xFFFFC857)
                                : const Color(0xFF4F8CFF),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            plan.badge,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: plan.isPopular
                                  ? const Color(0xFF1A1400)
                                  : Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    plan.duration,
                    style: const TextStyle(
                      fontSize: 13,
                      color: Color(0xFF9BA6C4),
                    ),
                  ),
                ],
              ),
            ),
            Text(
              plan.priceText,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: Color(0xFF00C896),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
