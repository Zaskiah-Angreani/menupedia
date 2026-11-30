import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/auth_service.dart';
import '../widgets/app_text_styles.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/primary_button.dart';
import 'register_screen.dart';
import 'home_screen.dart';
import 'admin_screen.dart';
import 'admin_resto_dashboard_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _isLoading = false;

  static const String _adminEmail = 'admin@menupedia.com';

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    try {
      final role = await AuthService().login(
        _emailController.text.trim(),
        _passwordController.text,
      );

      if (!mounted) return;

      Widget next;
      if (role == 'admin') {
        next = const AdminScreen();
      } else if (role == 'admin_resto') {
        final restoId = AuthService.restaurantId;
        if (restoId == null || restoId.isEmpty) {
          await AuthService().logout();
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                  'Akun resto belum terhubung ke restoran (restaurantId kosong).'),
              backgroundColor: Colors.red,
            ),
          );
          return;
        }
        next = AdminRestoDashboardScreen(restaurantId: restoId);
      } else {
        next = const HomeScreen();
      }

      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => next),
      );
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AuthService.errorMessage(e)),
          backgroundColor: Colors.deepOrange,
        ),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _openRegister() async {
    final result = await Navigator.of(context).push(
      MaterialPageRoute(builder: (context) => const RegisterScreen()),
    );

    if (result != null && result is Map<String, String>) {
      setState(() {
        _emailController.text = result['email'] ?? '';
        _passwordController.clear();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: MediaQuery.of(context).size.height - 100,
              ),
              child: IntrinsicHeight(
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Icon(
                        Icons.restaurant_menu,
                        size: 80,
                        color: Color(0xFFFF6B00),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Masuk ke MenuPedia',
                        textAlign: TextAlign.center,
                        style: AppTextStyles.heading1,
                      ),
                      const SizedBox(height: 32),
                      CustomTextField(
                        controller: _emailController,
                        labelText: 'Email',
                        hintText: '@gmail.com',
                        prefixIcon: Icons.email,
                        keyboardType: TextInputType.emailAddress,
                        outlined: true,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Email tidak boleh kosong';
                          }
                          final email = value.trim().toLowerCase();
                          if (!email.contains('@') || !email.contains('.')) {
                            return 'Format email tidak valid';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      CustomTextField(
                        controller: _passwordController,
                        labelText: 'Password',
                        prefixIcon: Icons.lock,
                        obscureText: true,
                        outlined: true,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Password tidak boleh kosong';
                          }
                          final email =
                          _emailController.text.trim().toLowerCase();
                          if (value.length < 8 && email != _adminEmail) {
                            return 'Password minimal harus 8 karakter/angka';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 24),
                      PrimaryButton(
                        text: 'LOGIN',
                        isLoading: _isLoading,
                        onPressed: _login,
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text('Belum punya akun?',
                              style: AppTextStyles.body),
                          TextButton(
                            onPressed: _openRegister,
                            child: Text(
                              'Daftar Sekarang',
                              style: AppTextStyles.bodyBold.copyWith(
                                color: const Color(0xFFFF6B00),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}