import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/auth_service.dart';
import '../widgets/app_text_styles.dart';
import '../widgets/auth_backdrop.dart';
import '../widgets/primary_button.dart';
import 'login_screen.dart';

class RegisterScreen extends StatefulWidget {
  final bool fromLogin;

  const RegisterScreen({super.key, this.fromLogin = false});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  bool _isLoading = false;
  bool _obscurePassword = true;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    final auth = AuthService();
    final email = _emailController.text.trim();

    try {
      await auth.register(
        name: _nameController.text.trim(),
        email: email,
        password: _passwordController.text,
        phone: _phoneController.text.trim(),
      );
      await auth.logout();

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Registrasi Berhasil! Silakan Login.'),
          backgroundColor: Colors.green,
        ),
      );
      if (widget.fromLogin) {
        Navigator.of(context).pop({'email': email});
      } else {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (context) => LoginScreen(initialEmail: email),
          ),
        );
      }
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AuthService.errorMessage(e)),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _goToLogin() {
    if (widget.fromLogin) {
      Navigator.of(context).pop();
    } else {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => const LoginScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AuthBackdrop(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: IconButton(
                      icon:
                          const Icon(Icons.arrow_back, color: Colors.black87),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Hello,\nWelcome!',
                    style: TextStyle(
                      fontFamily: AppTextStyles.fontFamily,
                      fontSize: 30,
                      fontWeight: FontWeight.bold,
                      height: 1.2,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Buat akun MenuPedia untuk mulai pesan dan reservasi meja.',
                    style: AppTextStyles.caption
                        .copyWith(color: Colors.grey.shade700),
                  ),
                  const SizedBox(height: 24),
                  AuthLabeledField(
                    label: 'Nama Lengkap',
                    controller: _nameController,
                    hintText: 'Masukkan nama lengkap Anda',
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Nama tidak boleh kosong';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  AuthLabeledField(
                    label: 'Email',
                    controller: _emailController,
                    hintText: 'nama@gmail.com',
                    keyboardType: TextInputType.emailAddress,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Email tidak boleh kosong';
                      }
                      if (!value.trim().endsWith('@gmail.com')) {
                        return 'Email wajib menggunakan @gmail.com';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  AuthLabeledField(
                    label: 'Password',
                    controller: _passwordController,
                    hintText: 'Minimal 8 karakter/angka',
                    helperText: 'Minimal 8 karakter/angka',
                    obscureText: _obscurePassword,
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscurePassword
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                        color: Colors.grey,
                      ),
                      onPressed: () {
                        setState(() => _obscurePassword = !_obscurePassword);
                      },
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Password tidak boleh kosong';
                      }
                      if (value.length < 8) {
                        return 'Password minimal 8 angka/huruf';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  AuthLabeledField(
                    label: 'Nomor HP (Opsional)',
                    controller: _phoneController,
                    hintText: 'Contoh: 08123456789',
                    keyboardType: TextInputType.phone,
                  ),
                  const SizedBox(height: 26),
                  PrimaryButton(
                    text: 'Create Account',
                    isLoading: _isLoading,
                    onPressed: _register,
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        'Sudah punya akun? ',
                        style: AppTextStyles.body,
                      ),
                      GestureDetector(
                        onTap: _goToLogin,
                        child: Text(
                          'Log In',
                          style: AppTextStyles.bodyBold.copyWith(
                            color: AuthBackdrop.brandOrange,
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
    );
  }
}
