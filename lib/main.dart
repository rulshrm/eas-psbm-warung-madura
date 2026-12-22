import 'package:flutter/material.dart';
import 'theme/app_theme.dart';
import 'pages/login_page.dart';

void main() {
  runApp(const WarungMaduraApp());
}

class WarungMaduraApp extends StatelessWidget {
  const WarungMaduraApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Warung Madura',
      theme: AppTheme.lightTheme,
      home: const LoginPage(),
    );
  }
}
