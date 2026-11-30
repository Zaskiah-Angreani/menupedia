import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/firestore_service.dart';
import '../widgets/app_text_styles.dart';
import '../widgets/reservation_card.dart';

typedef ReservationItem = Map<String, dynamic>;

class ReservationHistoryScreen extends StatefulWidget {
  const ReservationHistoryScreen({super.key});

  @override
  State<ReservationHistoryScreen> createState() =>
      _ReservationHistoryScreenState();
}

class _ReservationHistoryScreenState extends State<ReservationHistoryScreen> {
  final _firestore = FirestoreService();

  bool _canModify(DateTime? rawDate) {
    if (rawDate == null) return true;
    final now = DateTime.now();
    final difference =
        rawDate.difference(DateTime(now.year, now.month, now.day)).inDays;
    return difference >= 1;
  }

  void _showEditDialog(ReservationItem reservation) {
    final nameController = TextEditingController(text: reservation['name']);
    final notesController = TextEditingController(text: reservation['notes']);
    int guests = reservation['guests'];

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Edit Reservasi Meja',
                  style: AppTextStyles.heading2),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Restoran: ${reservation['restaurantName']}',
                      style: AppTextStyles.caption
                          .copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 16),
                    const Text('Nama Pemesan', style: AppTextStyles.body),
                    TextField(
                        controller: nameController, style: AppTextStyles.body),
                    const SizedBox(height: 12),
                    const Text('Jumlah Kursi', style: AppTextStyles.body),
                    DropdownButton<int>(
                      value: guests,
                      isExpanded: true,
                      items: List.generate(10, (index) => index + 1).map((val) {
                        return DropdownMenuItem(
                            value: val,
                            child: Text('$val Orang', style: AppTextStyles.body));
                      }).toList(),
                      onChanged: (val) {
                        setDialogState(() => guests = val!);
                      },
                    ),
                    const SizedBox(height: 12),
                    const Text('Catatan Khusus', style: AppTextStyles.body),
                    TextField(
                        controller: notesController, style: AppTextStyles.body),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Batal', style: AppTextStyles.body),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFFF6B00)),
                  onPressed: () async {
                    try {
                      await _firestore.updateReservation(
                        reservation['id'],
                        {
                          'name': nameController.text.trim(),
                          'guests': guests,
                          'notes': notesController.text.trim(),
                        },
                      );
                      if (!context.mounted) return;
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Reservasi berhasil diperbarui!'),
                          backgroundColor: Colors.green,
                        ),
                      );
                    } catch (e) {
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Gagal memperbarui: $e'),
                          backgroundColor: Colors.red,
                        ),
                      );
                    }
                  },
                  child: const Text('Simpan', style: AppTextStyles.button),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _delete(String id) async {
    try {
      await _firestore.deleteReservation(id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Reservasi dibatalkan/dihapus.')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menghapus: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Riwayat Reservasi Meja'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 1,
      ),
      body: uid == null
          ? const Center(child: Text('Silakan login terlebih dahulu.'))
          : StreamBuilder<List<ReservationItem>>(
        stream: _firestore.streamUserReservations(uid),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final reservations = snapshot.data!;

          if (reservations.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.event_busy,
                      size: 60, color: Colors.grey[400]),
                  const SizedBox(height: 12),
                  const Text('Belum ada riwayat reservasi meja.',
                      style: AppTextStyles.caption),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: reservations.length,
            itemBuilder: (context, index) {
              final res = reservations[index];
              final bool allowAction = _canModify(res['rawDate']);

              return ReservationCard(
                reservation: res,
                allowAction: allowAction,
                onEdit: () => _showEditDialog(res),
                onDelete: () => _delete(res['id']),
              );
            },
          );
        },
      ),
    );
  }
}