import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../services/firestore_service.dart';
import '../widgets/app_text_styles.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/primary_button.dart';

class ReservationFormScreen extends StatefulWidget {
  final Map<String, dynamic> restaurant;
  final String buttonText;
  const ReservationFormScreen({
    super.key,
    required this.restaurant,
    this.buttonText = 'Simpan Reservasi',
  });

  @override
  State<ReservationFormScreen> createState() => _ReservationFormScreenState();
}

class _ReservationFormScreenState extends State<ReservationFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();
  final FirestoreService _firestore = FirestoreService();

  int _selectedGuests = 2;
  DateTime _selectedDate = DateTime.now().add(const Duration(days: 1));
  TimeOfDay _selectedTime = const TimeOfDay(hour: 19, minute: 0);
  bool _isSaving = false;

  @override
  void dispose() {
    _nameController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate() || _isSaving) return;

    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Silakan login terlebih dahulu untuk reservasi.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isSaving = true);

    final restoId = widget.restaurant['id']?.toString() ?? '';
    final restoName = widget.restaurant['name']?.toString() ?? 'Restoran';
    final formattedDate =
        '${_selectedDate.day}-${_selectedDate.month}-${_selectedDate.year}';
    final formattedTime = _selectedTime.format(context);

    final reservationData = <String, dynamic>{
      'userId': uid,
      'restaurantId': restoId,
      'restaurantName': restoName,
      'queueCode': FirestoreService.generateQueueCode(restoId),
      'name': _nameController.text.trim(),
      'guests': _selectedGuests,
      'date': formattedDate,
      'time': formattedTime,
      'notes': _notesController.text.trim(),
      'status': 'Pending',
      'rejectReason': '',
      'createdAt': DateTime.now().millisecondsSinceEpoch,
    };

    try {
      await _firestore.addReservation(reservationData);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Reservasi berhasil dikirim!'),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pop(context, reservationData);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menyimpan reservasi: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _pickDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 90)),
      builder: (context, child) {
        return Theme(
          data: ThemeData.light().copyWith(
            colorScheme: const ColorScheme.light(primary: Color(0xFFFF6B00)),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _pickTime(BuildContext context) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
      builder: (context, child) {
        return Theme(
          data: ThemeData.light().copyWith(
            colorScheme: const ColorScheme.light(primary: Color(0xFFFF6B00)),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() => _selectedTime = picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Reservasi Meja'),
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
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.orange.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                  border:
                      Border.all(color: Colors.orange.withValues(alpha: 0.3)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.restaurant, color: Color(0xFFFF6B00)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Restoran Tujuan:',
                              style: AppTextStyles.caption),
                          Text(widget.restaurant['name']?.toString() ?? '',
                              style: AppTextStyles.cardTitle),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              const Text('Nama Pemesan', style: AppTextStyles.bodyBold),
              const SizedBox(height: 8),
              CustomTextField(
                controller: _nameController,
                hintText: 'Masukkan nama lengkap',
                prefixIcon: Icons.person_outline,
                validator: (value) => (value == null || value.trim().isEmpty)
                    ? 'Nama pemesan tidak boleh kosong!'
                    : null,
              ),
              const SizedBox(height: 20),
              const Text('Jumlah Kursi / Tamu', style: AppTextStyles.bodyBold),
              const SizedBox(height: 8),
              DropdownButtonFormField<int>(
                initialValue: _selectedGuests,
                style: AppTextStyles.body,
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.group_outlined),
                  filled: true,
                  fillColor: Colors.grey[100],
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none),
                ),
                items: List.generate(10, (index) => index + 1).map((int value) {
                  return DropdownMenuItem<int>(
                    value: value,
                    child: Text('$value Orang Kursi'),
                  );
                }).toList(),
                onChanged: (newValue) {
                  setState(() => _selectedGuests = newValue!);
                },
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Tanggal Reservasi',
                            style: AppTextStyles.bodyBold),
                        const SizedBox(height: 8),
                        InkWell(
                          onTap: () => _pickDate(context),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 16),
                            decoration: BoxDecoration(
                              color: Colors.grey[100],
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.calendar_today,
                                    size: 18, color: Colors.grey),
                                const SizedBox(width: 8),
                                Text(
                                    '${_selectedDate.day}-${_selectedDate.month}-${_selectedDate.year}',
                                    style: AppTextStyles.body),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Jam Reservasi',
                            style: AppTextStyles.bodyBold),
                        const SizedBox(height: 8),
                        InkWell(
                          onTap: () => _pickTime(context),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 16),
                            decoration: BoxDecoration(
                              color: Colors.grey[100],
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.access_time,
                                    size: 18, color: Colors.grey),
                                const SizedBox(width: 8),
                                Text(_selectedTime.format(context),
                                    style: AppTextStyles.body),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              const Text('Catatan Khusus (Opsional)',
                  style: AppTextStyles.bodyBold),
              const SizedBox(height: 8),
              CustomTextField(
                controller: _notesController,
                maxLines: 3,
                hintText: 'Contoh: Minta dekat jendela, kursi bayi, dll.',
              ),
              const SizedBox(height: 32),
              PrimaryButton(
                text: widget.buttonText,
                isLoading: _isSaving,
                onPressed: _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}