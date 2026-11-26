import 'package:flutter/material.dart';
import '../widgets/app_text_styles.dart';
import '../widgets/reservation_card.dart';

typedef ReservationItem = Map<String, dynamic>;

class ReservationHistoryScreen extends StatefulWidget {
  final List<ReservationItem> reservations;
  final Function(String id, ReservationItem updatedData) onUpdate;
  final Function(String id) onDelete;

  const ReservationHistoryScreen({
    super.key,
    required this.reservations,
    required this.onUpdate,
    required this.onDelete,
  });

  @override
  State<ReservationHistoryScreen> createState() =>
      _ReservationHistoryScreenState();
}

class _ReservationHistoryScreenState extends State<ReservationHistoryScreen> {
  late List<ReservationItem> _localReservations;

  @override
  void initState() {
    super.initState();
    _localReservations = List<ReservationItem>.from(widget.reservations);
  }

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
                  onPressed: () {
                    final updatedData = <String, dynamic>{
                      ...reservation,
                      'name': nameController.text.trim(),
                      'guests': guests,
                      'notes': notesController.text.trim(),
                    };

                    // 1. Update tampilan halaman Riwayat Reservasi langsung
                    setState(() {
                      final index = _localReservations
                          .indexWhere((item) => item['id'] == reservation['id']);
                      if (index != -1) {
                        _localReservations[index] = updatedData;
                      }
                    });

                    // 2. Sinkronkan ke data utama di HomeScreen
                    widget.onUpdate(reservation['id'], updatedData);

                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Reservasi berhasil diperbarui!'),
                        backgroundColor: Colors.green,
                      ),
                    );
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Riwayat Reservasi Meja'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 1,
      ),
      body: _localReservations.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.event_busy, size: 60, color: Colors.grey[400]),
                  const SizedBox(height: 12),
                  const Text('Belum ada riwayat reservasi meja.',
                      style: AppTextStyles.caption),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _localReservations.length,
              itemBuilder: (context, index) {
                final res = _localReservations[index];
                final bool allowAction = _canModify(res['rawDate']);

                return ReservationCard(
                  reservation: res,
                  allowAction: allowAction,
                  onEdit: () => _showEditDialog(res),
                  onDelete: () {
                    setState(() {
                      _localReservations
                          .removeWhere((item) => item['id'] == res['id']);
                    });
                    widget.onDelete(res['id']);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text('Reservasi dibatalkan/dihapus.')),
                    );
                  },
                );
              },
            ),
    );
  }
}