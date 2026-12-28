/// مدل داده برای طرح‌های اشتراک آزمایشی
class SubscriptionPlan {
  final String id;
  final String title;
  final String duration;
  final String priceText;
  final String badge;
  final bool isPopular;

  const SubscriptionPlan({
    required this.id,
    required this.title,
    required this.duration,
    required this.priceText,
    this.badge = '',
    this.isPopular = false,
  });

  static const List<SubscriptionPlan> defaultPlans = [
    SubscriptionPlan(
      id: 'monthly',
      title: 'اشتراک ماهانه',
      duration: '۱ ماه دسترسی نامحدود',
      priceText: '۴۹,۰۰۰ تومان',
    ),
    SubscriptionPlan(
      id: 'quarterly',
      title: 'اشتراک سه‌ماهه',
      duration: '۳ ماه دسترسی نامحدود',
      priceText: '۱۱۹,۰۰۰ تومان',
      badge: 'محبوب‌ترین',
      isPopular: true,
    ),
    SubscriptionPlan(
      id: 'yearly',
      title: 'اشتراک سالانه',
      duration: '۱۲ ماه دسترسی نامحدود',
      priceText: '۳۹۰,۰۰۰ تومان',
      badge: 'به‌صرفه‌ترین',
    ),
  ];
}
