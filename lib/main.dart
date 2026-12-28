import 'package:flutter/material.dart';
import 'screens/calculator_screen.dart';

void main() {
  runApp(const PersianCalculatorApp());
}

/// ویجت اصلی برنامه ماشین حساب فارسی
class PersianCalculatorApp extends StatelessWidget {
  const PersianCalculatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ماشین حساب فارسی',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        useMaterial3: true,
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF4F8CFF),
          secondary: Color(0xFF00C896),
          surface: Color(0xFF161822),
          error: Color(0xFFFF5C75),
        ),
        scaffoldBackgroundColor: const Color(0xFF0E1017),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF0E1017),
          elevation: 0,
          centerTitle: true,
        ),
      ),
      // راست‌به‌چپ کردن کل برنامه برای زبان فارسی
      builder: (context, child) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: const CalculatorScreen(),
    );
  }
}
