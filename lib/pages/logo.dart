import 'dart:async';
import 'package:felamhafinal/pages/login_page.dart';
import 'package:flutter/material.dart';

class LogoScreen extends StatefulWidget {
  final bool isDark;
  final ValueChanged<bool> toggleTheme;

  const LogoScreen({
    super.key,
    required this.isDark,
    required this.toggleTheme,
  });

  @override
  State<LogoScreen> createState() => _LogoScreenState();
}

class _LogoScreenState extends State<LogoScreen> {

  @override
  void initState() {
    super.initState();

    Timer(const Duration(milliseconds: 3000), () {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => LoginScreen(
            isDark: widget.isDark,
            toggleTheme: widget.toggleTheme,
          ),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: widget.isDark
          ? const Color(0xFF1E1E1E)
          : const Color.fromARGB(255, 253, 244, 233),
      body: Center(
        child: ClipOval(
          child: Image.asset(
            'assets/images/logo.jpeg',
            width: 180,
            height: 180,
            fit: BoxFit.cover,
          ),
        ),
      ),
    );
  }
}
