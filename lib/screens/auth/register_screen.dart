import 'package:flutter/material.dart';
import 'login_screen.dart';

/// Route kompatibel untuk langsung membuka halaman Auth pada tab `Create Account`.
class RegisterScreen extends StatelessWidget {
  const RegisterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const LoginScreen(initialSignUp: true);
  }
}
