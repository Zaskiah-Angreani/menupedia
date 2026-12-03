import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/auth_service.dart';
import '../widgets/app_text_styles.dart';
import '../widgets/auth_backdrop.dart';
import '../widgets/primary_button.dart';
import 'register_screen.dart';
import 'home_screen.dart';
import 'admin_screen.dart';
import 'admin_resto_dashboard_screen.dart';

class LoginScreen extends StatefulWidget {
  final String? initialEmail;

  const LoginScreen({super.key, this.initialEmail});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _emailController =
      TextEditingController(text: widget.initialEmail ?? '');
  final TextEditingController _passwordController = TextEditingController();
  bool _isLoading = false;
  bool _obscurePassword = true;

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

      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => next),
        (route) => false,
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
      MaterialPageRoute(
        builder: (context) => const RegisterScreen(fromLogin: true),
      ),
    );

    if (result != null && result is Map<String, String>) {
      setState(() {
        _emailController.text = result['email'] ?? '';
        _passwordController.clear();
      });
    }
  }

  void _showForgotPasswordDialog() {
    final resetController =
        TextEditingController(text: _emailController.text.trim());
    bool isSending = false;

    showDialog(
      context: context,
      builder: (dialogCtx) => StatefulBuilder(
        builder: (dialogCtx, setDialogState) => AlertDialog(
          title: const Text('Reset Password', style: AppTextStyles.heading2),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Masukkan email akun Anda untuk menerima tautan reset password.',
                style: AppTextStyles.body,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: resetController,
                keyboardType: TextInputType.emailAddress,
                style: AppTextStyles.body,
                decoration: InputDecoration(
                  hintText: 'email@contoh.com',
                  hintStyle: AppTextStyles.caption,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: isSending ? null : () => Navigator.pop(dialogCtx),
              child: const Text('Batal', style: AppTextStyles.caption),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AuthBackdrop.brandOrange,
                foregroundColor: Colors.white,
              ),
              onPressed: isSending
                  ? null
                  : () async {
                      final email = resetController.text.trim();
                      if (email.isEmpty || !email.contains('@')) {
                        ScaffoldMessenger.of(dialogCtx).showSnackBar(
                          const SnackBar(
                            content: Text('Masukkan format email yang valid.'),
                            backgroundColor: Colors.orange,
                          ),
                        );
                        return;
                      }
                      setDialogState(() => isSending = true);
                      try {
                        await FirebaseAuth.instance
                            .sendPasswordResetEmail(email: email);
                        if (!dialogCtx.mounted) return;
                        Navigator.pop(dialogCtx);
                        if (!mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                                'Email reset password telah dikirim. Cek kotak masuk Anda.'),
                            backgroundColor: Colors.green,
                          ),
                        );
                      } on FirebaseAuthException catch (e) {
                        if (dialogCtx.mounted) {
                          setDialogState(() => isSending = false);
                          ScaffoldMessenger.of(dialogCtx).showSnackBar(
                            SnackBar(
                              content: Text(AuthService.errorMessage(e)),
                              backgroundColor: Colors.red,
                            ),
                          );
                        }
                      }
                    },
              child: const Text('Kirim', style: AppTextStyles.button),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final canPop = Navigator.canPop(context);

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
                    child: canPop
                        ? IconButton(
                            icon: const Icon(Icons.arrow_back,
                                color: Colors.black87),
                            onPressed: () => Navigator.pop(context),
                          )
                        : const SizedBox(height: 48),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Login',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: AppTextStyles.fontFamily,
                      fontSize: 30,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Masuk ke akun MenuPedia Anda',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.caption
                        .copyWith(color: Colors.grey.shade700),
                  ),
                  const SizedBox(height: 36),
                  AuthLabeledField(
                    label: 'Email',
                    controller: _emailController,
                    hintText: 'Masukkan email Anda',
                    keyboardType: TextInputType.emailAddress,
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
                  const SizedBox(height: 18),
                  AuthLabeledField(
                    label: 'Password',
                    controller: _passwordController,
                    hintText: 'Masukkan password Anda',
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
                      final email = _emailController.text.trim().toLowerCase();
                      if (value.length < 8 && email != _adminEmail) {
                        return 'Password minimal harus 8 karakter/angka';
                      }
                      return null;
                    },
                  ),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: _showForgotPasswordDialog,
                      child: Text(
                        'Lupa Password?',
                        style: AppTextStyles.caption.copyWith(
                          color: AuthBackdrop.brandOrange,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  PrimaryButton(
                    text: 'Log In',
                    isLoading: _isLoading,
                    onPressed: _login,
                  ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        'Belum punya akun? ',
                        style: AppTextStyles.body,
                      ),
                      GestureDetector(
                        onTap: _openRegister,
                        child: Text(
                          'Create Account',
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
