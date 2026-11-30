import 'package:flutter/material.dart';
import '../widgets/app_text_styles.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/primary_button.dart';
import '../services/auth_service.dart';
import '../models/user_data.dart';

class EditProfileScreen extends StatefulWidget {
  final String initialName;
  final String initialPhone;
  final String initialCity;

  const EditProfileScreen({
    super.key,
    required this.initialName,
    required this.initialPhone,
    required this.initialCity,
  });

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _nameController;
  late TextEditingController _phoneController;
  late TextEditingController _cityController;

  bool _isSaving = false;

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);
    try {
      await AuthService().updateProfile(
        name: _nameController.text.trim(),
        phone: _phoneController.text.trim(),
        city: _cityController.text.trim(),
      );

      if (!mounted) return;
      Navigator.pop(context, {
        'name': _nameController.text.trim(),
        'phone': _phoneController.text.trim(),
        'city': _cityController.text.trim(),
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menyimpan profil: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initialName);
    _phoneController = TextEditingController(text: widget.initialPhone);
    _cityController = TextEditingController(text: widget.initialCity);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _cityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Profil Pengguna'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 1,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Center(
                child: CircleAvatar(
                  radius: 40,
                  backgroundColor: Color(0xFFFF6B00),
                  child: Icon(Icons.person, size: 50, color: Colors.white),
                ),
              ),
              const SizedBox(height: 24),
              const Text('Nama Lengkap', style: AppTextStyles.bodyBold),
              const SizedBox(height: 8),
              CustomTextField(
                controller: _nameController,
                prefixIcon: Icons.person_outline,
                validator: (value) => (value == null || value.trim().isEmpty)
                    ? 'Nama tidak boleh kosong!'
                    : null,
              ),
              const SizedBox(height: 20),
              const Text('Email', style: AppTextStyles.bodyBold),
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.email_outlined, color: Colors.grey),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        UserData.email,
                        style: AppTextStyles.body.copyWith(color: Colors.grey),
                      ),
                    ),
                    const Icon(Icons.lock_outline, size: 18, color: Colors.grey),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              const Text('Nomor Handphone', style: AppTextStyles.bodyBold),
              const SizedBox(height: 8),
              CustomTextField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                prefixIcon: Icons.phone_outlined,
                hintText: 'Belum diisi',
                validator: (value) => (value == null || value.trim().isEmpty)
                    ? 'Nomor HP tidak boleh kosong!'
                    : null,
              ),
              const SizedBox(height: 20),
              const Text('Kota Asal', style: AppTextStyles.bodyBold),
              const SizedBox(height: 8),
              CustomTextField(
                controller: _cityController,
                prefixIcon: Icons.location_city_outlined,
                hintText: 'Belum diisi',
                validator: (value) => (value == null || value.trim().isEmpty)
                    ? 'Kota asal tidak boleh kosong!'
                    : null,
              ),
              const SizedBox(height: 32),
              PrimaryButton(
                text: 'Simpan Perubahan',
                isLoading: _isSaving,
                onPressed: _save,
              ),
            ],
          ),
        ),
      ),
    );
  }
}