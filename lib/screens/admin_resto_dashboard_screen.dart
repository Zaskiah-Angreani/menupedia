import 'package:flutter/material.dart';
import '../models/restaurant_store.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import '../widgets/app_text_styles.dart';
import '../widgets/status_badge.dart';
import 'login_screen.dart';

class AdminRestoDashboardScreen extends StatefulWidget {
  final String restaurantId;

  const AdminRestoDashboardScreen({
    super.key,
    required this.restaurantId,
  });

  @override
  State<AdminRestoDashboardScreen> createState() =>
      _AdminRestoDashboardScreenState();
}

class _AdminRestoDashboardScreenState extends State<AdminRestoDashboardScreen> {
  final _firestore = FirestoreService();

  late final Stream<RestaurantMap?> _restaurantStream =
  _firestore.streamRestaurant(widget.restaurantId);
  late final Stream<List<ReservationMap>> _reservationsStream =
  _firestore.streamRestaurantReservations(widget.restaurantId);

  Future<void> _toggleFullBooked(bool val) async {
    try {
      await _firestore.setFullBooked(widget.restaurantId, val);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            val
                ? 'Status restoran diubah menjadi FULL BOOKED.'
                : 'Status restoran dibuka untuk reservasi.',
          ),
          backgroundColor: val ? Colors.red : Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal mengubah status: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _logout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Keluar', style: AppTextStyles.heading2),
        content: const Text('Yakin ingin keluar dari Admin Resto?',
            style: AppTextStyles.body),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal', style: AppTextStyles.caption),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text('Keluar',
                style: AppTextStyles.bodyBold.copyWith(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    await AuthService().logout();
    if (!mounted) return;

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (context) => const LoginScreen()),
          (route) => false,
    );
  }

  Future<void> _updateStatus(String reservationId, String newStatus,
      {String reason = ''}) async {
    try {
      await _firestore.setReservationStatus(reservationId, newStatus,
          reason: reason);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            newStatus == 'Accepted'
                ? 'Pesanan diterima!'
                : 'Pesanan ditolak.',
          ),
          backgroundColor: newStatus == 'Accepted' ? Colors.green : Colors.red,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal memperbarui status: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _showRejectDialog(String reservationId) {
    final reasonController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Tolak Pesanan', style: AppTextStyles.heading2),
        content: TextField(
          controller: reasonController,
          style: AppTextStyles.body,
          decoration: const InputDecoration(
            labelText: 'Alasan Penolakan',
            hintText: 'Contoh: Meja sudah penuh jam tersebut',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal', style: AppTextStyles.caption),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red, foregroundColor: Colors.white),
            onPressed: () {
              if (reasonController.text.trim().isNotEmpty) {
                _updateStatus(reservationId, 'Rejected',
                    reason: reasonController.text.trim());
                Navigator.pop(context);
              }
            },
            child: const Text('Tolak', style: AppTextStyles.button),
          ),
        ],
      ),
    );
  }

  String _typeLabel(String type) {
    switch (type) {
      case 'order':
        return 'Pesanan Makanan';
      case 'booking_order':
        return 'Reservasi + Pesanan';
      default:
        return 'Reservasi Meja';
    }
  }

  Widget _buildItems(ReservationMap res) {
    final items = (res['items'] as List?) ?? [];
    final total = (res['total'] as num?) ?? 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 6),
        const Text('🍽️ Pesanan:', style: AppTextStyles.bodyBold),
        for (final it in items)
          Padding(
            padding: const EdgeInsets.only(left: 22, top: 2),
            child: Text('${it['qty']}x ${it['name']}',
                style: AppTextStyles.body),
          ),
        Padding(
          padding: const EdgeInsets.only(left: 22, top: 4),
          child: Text(
            'Total: Rp ${total.toStringAsFixed(0)}',
            style: AppTextStyles.bodyBold
                .copyWith(color: const Color(0xFFFF6B00)),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<RestaurantMap?>(
      stream: _restaurantStream,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Scaffold(
            body: Center(child: Text('Error: ${snapshot.error}')),
          );
        }
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final resto = snapshot.data;
        final restoName =
            resto?['name']?.toString() ?? 'Restoran Tidak Dikenal';
        final restoCategory = resto?['category']?.toString() ?? '';
        final isFullBooked = (resto?['isFullBooked'] as bool?) ?? false;

        return Scaffold(
          backgroundColor: Colors.grey[100],
          appBar: AppBar(
            title: const Text('Dashboard Resto v2',
                style: AppTextStyles.appBarTitle),
            backgroundColor: const Color(0xFFFF6B00),
            foregroundColor: Colors.white,
            elevation: 0,
            actions: [
              IconButton(
                icon: const Icon(Icons.logout),
                tooltip: 'Keluar',
                onPressed: _logout,
              ),
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'KELOLA RESTORAN',
                  style: AppTextStyles.caption.copyWith(
                    color: const Color(0xFFFF6B00),
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 4),
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 10,
                  runSpacing: 6,
                  children: [
                    Text(
                      restoName,
                      style: AppTextStyles.heading1.copyWith(
                        fontSize: 22,
                        color: Colors.black87,
                      ),
                    ),
                    if (restoCategory.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color:
                          const Color(0xFFFF6B00).withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          restoCategory,
                          style: AppTextStyles.caption.copyWith(
                            color: const Color(0xFFFF6B00),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 18),

                // Kotak switch status reservasi / full booked
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: isFullBooked
                        ? Colors.red.shade50
                        : Colors.green.shade50,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isFullBooked
                          ? Colors.red.shade200
                          : Colors.green.shade200,
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              isFullBooked
                                  ? 'Status: FULL BOOKED 🛑'
                                  : 'Status: MENERIMA RESERVASI 🟢',
                              style: AppTextStyles.cardTitle.copyWith(
                                color: isFullBooked
                                    ? Colors.red.shade800
                                    : Colors.green.shade800,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              isFullBooked
                                  ? 'User tidak bisa melakukan reservasi baru.'
                                  : 'Restoran siap menerima reservasi baru.',
                              style: AppTextStyles.caption.copyWith(
                                color: Colors.grey.shade700,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Switch(
                        value: isFullBooked,
                        activeThumbColor: Colors.red,
                        onChanged: _toggleFullBooked,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                StreamBuilder<List<ReservationMap>>(
                  stream: _reservationsStream,
                  builder: (context, resSnap) {
                    if (resSnap.hasError) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 24),
                        child: Text('Error: ${resSnap.error}'),
                      );
                    }
                    if (!resSnap.hasData) {
                      return const Padding(
                        padding: EdgeInsets.symmetric(vertical: 24),
                        child: Center(child: CircularProgressIndicator()),
                      );
                    }

                    final reservations = resSnap.data!;

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Daftar Pesanan Masuk (${reservations.length})',
                          style: AppTextStyles.heading2,
                        ),
                        const SizedBox(height: 12),
                        reservations.isEmpty
                            ? const Center(
                          child: Padding(
                            padding: EdgeInsets.symmetric(vertical: 32),
                            child: Text(
                              'Belum ada pesanan masuk untuk restoran ini.',
                              style: AppTextStyles.caption,
                            ),
                          ),
                        )
                            : ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: reservations.length,
                          itemBuilder: (context, index) {
                            final res = reservations[index];
                            final type =
                                res['type']?.toString() ?? 'booking';
                            final hasBooking = type != 'order';
                            final hasOrder = type != 'booking';
                            final status =
                                res['status']?.toString() ?? 'Pending';
                            final isPending = status == 'Pending';
                            final queueCode =
                                res['queueCode']?.toString() ?? '-';
                            final rejectReason =
                                res['rejectReason']?.toString() ?? '';
                            final queueOrder = index + 1;

                            return Card(
                              color: Colors.white,
                              margin: const EdgeInsets.only(bottom: 12),
                              shape: RoundedRectangleBorder(
                                  borderRadius:
                                  BorderRadius.circular(12)),
                              child: Padding(
                                padding: const EdgeInsets.all(14.0),
                                child: Column(
                                  crossAxisAlignment:
                                  CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                      MainAxisAlignment
                                          .spaceBetween,
                                      children: [
                                        Expanded(
                                          child: Row(
                                            children: [
                                              Container(
                                                padding: const EdgeInsets
                                                    .symmetric(
                                                    horizontal: 8,
                                                    vertical: 4),
                                                margin:
                                                const EdgeInsets.only(
                                                    right: 8),
                                                decoration: BoxDecoration(
                                                  color: const Color(
                                                      0xFFFF6B00),
                                                  borderRadius:
                                                  BorderRadius
                                                      .circular(6),
                                                ),
                                                child: Text(
                                                  '#$queueOrder',
                                                  style: const TextStyle(
                                                    color: Colors.white,
                                                    fontWeight:
                                                    FontWeight.bold,
                                                    fontSize: 12,
                                                  ),
                                                ),
                                              ),
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment:
                                                  CrossAxisAlignment
                                                      .start,
                                                  children: [
                                                    Text(
                                                      res['name']
                                                          .toString(),
                                                      style:
                                                      AppTextStyles
                                                          .cardTitle,
                                                    ),
                                                    Text(
                                                      '${_typeLabel(type)} • $queueCode',
                                                      style: AppTextStyles
                                                          .caption
                                                          .copyWith(
                                                        color: const Color(
                                                            0xFFFF6B00),
                                                        fontWeight:
                                                        FontWeight
                                                            .bold,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        StatusBadge(status: status),
                                      ],
                                    ),
                                    const Divider(),
                                    if (hasBooking) ...[
                                      Text(
                                          '📅 Tanggal & Jam: ${res['date']} pukul ${res['time']}',
                                          style: AppTextStyles.body),
                                      Text(
                                          '👥 Jumlah Tamu: ${res['guests']} Orang',
                                          style: AppTextStyles.body),
                                    ],
                                    if (res['notes'] != null &&
                                        res['notes']
                                            .toString()
                                            .isNotEmpty)
                                      Text('📝 Catatan: ${res['notes']}',
                                          style: AppTextStyles.body),
                                    if (hasOrder) _buildItems(res),
                                    if (status == 'Rejected' &&
                                        rejectReason.isNotEmpty) ...[
                                      const SizedBox(height: 6),
                                      Text(
                                        'Alasan Penolakan: $rejectReason',
                                        style:
                                        AppTextStyles.caption.copyWith(
                                          color: Colors.red,
                                          fontStyle: FontStyle.italic,
                                        ),
                                      ),
                                    ],
                                    if (isPending) ...[
                                      const SizedBox(height: 12),
                                      Row(
                                        children: [
                                          Expanded(
                                            child: OutlinedButton(
                                              style: OutlinedButton
                                                  .styleFrom(
                                                  foregroundColor:
                                                  Colors.red),
                                              onPressed: () =>
                                                  _showRejectDialog(
                                                      res['id']
                                                          .toString()),
                                              child: Text('Tolak',
                                                  style: AppTextStyles
                                                      .bodyBold),
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: ElevatedButton(
                                              style: ElevatedButton
                                                  .styleFrom(
                                                backgroundColor:
                                                Colors.green,
                                                foregroundColor:
                                                Colors.white,
                                              ),
                                              onPressed: () =>
                                                  _updateStatus(
                                                      res['id']
                                                          .toString(),
                                                      'Accepted'),
                                              child: Text('Terima',
                                                  style: AppTextStyles
                                                      .button),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}