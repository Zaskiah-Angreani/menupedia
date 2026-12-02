import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/user_data.dart';
import '../services/firestore_service.dart';
import '../widgets/app_text_styles.dart';
import '../widgets/primary_button.dart';
import 'reservation_form_screen.dart';

typedef MenuItem = Map<String, dynamic>;

class DetailRestaurantScreen extends StatefulWidget {
  final Map<String, dynamic> restaurant;
  final Function(Map<String, dynamic>) onReservationAdded;
  final VoidCallback onNavigateToHistory;

  const DetailRestaurantScreen({
    super.key,
    required this.restaurant,
    required this.onReservationAdded,
    required this.onNavigateToHistory,
  });

  @override
  State<DetailRestaurantScreen> createState() => _DetailRestaurantScreenState();
}

class _DetailRestaurantScreenState extends State<DetailRestaurantScreen> {
  late List<MenuItem> menuList;

  // Draft reservasi meja yang menunggu pilihan menu
  // (alur "booking dulu, lalu pesan makanan")
  Map<String, dynamic>? _pendingBooking;

  bool get _isFullBooked =>
      (widget.restaurant['isFullBooked'] as bool?) ?? false;

  @override
  void initState() {
    super.initState();
    menuList = List<MenuItem>.from(
      widget.restaurant['menus'].map((menu) => {
        'name': menu['name'],
        'price': menu['price'],
        'qty': 0,
      }),
    );
  }

  void _updateQty(int index, int delta) {
    setState(() {
      int newQty = menuList[index]['qty'] + delta;
      if (newQty >= 0) {
        menuList[index]['qty'] = newQty;
      }
    });
  }

  Future<bool?> _askYesNo({
    required String title,
    required String message,
    required String yesText,
    required String noText,
  }) {
    return showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Text(title, style: AppTextStyles.heading2),
        content: Text(message, style: AppTextStyles.body),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(noText, style: AppTextStyles.caption),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFF6B00),
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: Text(yesText, style: AppTextStyles.button),
          ),
        ],
      ),
    );
  }

  // Menyimpan satu transaksi ke Firestore:
  // order (makanan saja), booking (meja saja), atau booking_order (keduanya)
  Future<bool> _saveTransaction({
    Map<String, dynamic>? order,
    Map<String, dynamic>? booking,
  }) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return false;

    final restoId = widget.restaurant['id']?.toString() ?? 'resto_01';
    final type = (booking != null && order != null)
        ? 'booking_order'
        : (booking != null ? 'booking' : 'order');

    final data = <String, dynamic>{
      'userId': uid,
      'restaurantId': restoId,
      'restaurantName': widget.restaurant['name'],
      'type': type,
      'createdAt': DateTime.now().millisecondsSinceEpoch,
      'queueCode': FirestoreService.generateQueueCode(restoId,
          prefix: booking != null ? 'MP' : 'OD'),
      'status': 'Pending',
      'rejectReason': '',
      'name': UserData.name.isEmpty ? 'Pelanggan' : UserData.name,
      ...?booking,
      ...?order,
    };

    try {
      await FirestoreService().addReservation(data);
      return true;
    } catch (e) {
      if (!mounted) return false;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menyimpan: $e'),
          backgroundColor: Colors.red,
        ),
      );
      return false;
    }
  }

  void _finish(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.green),
    );
    Navigator.pop(context);
    widget.onNavigateToHistory();
  }

  // Alur A: dimulai dari pesan makanan
  Future<void> _onConfirmOrder(Map<String, dynamic> order) async {
    // Sudah ada draft reservasi -> simpan gabungan tanpa bertanya lagi
    if (_pendingBooking != null) {
      final ok = await _saveTransaction(order: order, booking: _pendingBooking);
      if (ok) {
        _pendingBooking = null;
        _finish('Pesanan & reservasi meja berhasil disimpan!');
      }
      return;
    }

    // Restoran full booked -> hanya pesanan makanan
    if (_isFullBooked) {
      final ok = await _saveTransaction(order: order);
      if (ok) _finish('Pesanan berhasil dibuat!');
      return;
    }

    final wantBooking = await _askYesNo(
      title: 'Sekalian booking tempat?',
      message:
      'Pesananmu sudah siap. Mau sekalian reservasi meja di ${widget.restaurant['name']}?',
      yesText: 'Ya, booking tempat',
      noText: 'Tidak, pesan saja',
    );

    if (wantBooking != true) {
      final ok = await _saveTransaction(order: order);
      if (ok) _finish('Pesanan berhasil dibuat!');
      return;
    }

    if (!mounted) return;
    final booking = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(
        builder: (context) => ReservationFormScreen(
          restaurant: widget.restaurant,
          buttonText: 'Simpan Pesanan & Reservasi',
        ),
      ),
    );
    // Kalau form ditutup tanpa menyimpan, pesanan belum tersimpan
    if (booking == null) return;

    final ok = await _saveTransaction(order: order, booking: booking);
    if (ok) _finish('Pesanan & reservasi meja berhasil disimpan!');
  }

  // Alur B: dimulai dari reservasi meja
  Future<void> _startBookingFlow() async {
    final booking = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(
        builder: (context) => ReservationFormScreen(
          restaurant: widget.restaurant,
          buttonText: 'Lanjut',
        ),
      ),
    );
    if (booking == null || !mounted) return;

    final wantOrder = await _askYesNo(
      title: 'Sekalian pesan makanan?',
      message:
      'Reservasi mejamu sudah diisi. Mau sekalian memilih menu makanan?',
      yesText: 'Ya, pilih menu',
      noText: 'Tidak, reservasi saja',
    );
    if (!mounted) return;

    if (wantOrder == true) {
      setState(() => _pendingBooking = booking);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pilih menu, lalu tekan tombol pesan di bawah.'),
        ),
      );
      return;
    }

    final ok = await _saveTransaction(booking: booking);
    if (ok) _finish('Reservasi berhasil disimpan ke riwayat!');
  }

  void _showOrderReceipt(
      BuildContext context,
      List<MenuItem> items,
      double grandTotal,
      double subtotal,
      double tax,
      double service) {
    final orderedItems = items.where((item) => item['qty'] > 0).toList();

    final orderData = <String, dynamic>{
      'items': orderedItems
          .map((i) => {'name': i['name'], 'price': i['price'], 'qty': i['qty']})
          .toList(),
      'subtotal': subtotal,
      'tax': tax,
      'service': service,
      'total': grandTotal,
    };

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.of(context).viewInsets.bottom + 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text('Rincian Pesanan', style: AppTextStyles.heading2),
              Text(widget.restaurant['name'], style: AppTextStyles.caption),
              const Divider(height: 24),
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 200),
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: orderedItems.length,
                  itemBuilder: (context, index) {
                    final item = orderedItems[index];
                    final itemTotal = item['price'] * item['qty'];
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              '${item['qty']}x ${item['name']}',
                              style: AppTextStyles.body,
                            ),
                          ),
                          Text(
                            'Rp ${itemTotal.toStringAsFixed(0)}',
                            style: AppTextStyles.bodyBold,
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              const Divider(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Subtotal', style: AppTextStyles.body),
                  Text('Rp ${subtotal.toStringAsFixed(0)}',
                      style: AppTextStyles.body),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Pajak (10%)', style: AppTextStyles.body),
                  Text('Rp ${tax.toStringAsFixed(0)}',
                      style: AppTextStyles.body),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Biaya Layanan', style: AppTextStyles.body),
                  Text('Rp ${service.toStringAsFixed(0)}',
                      style: AppTextStyles.body),
                ],
              ),
              const Divider(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Total Pembayaran', style: AppTextStyles.cardTitle),
                  Text(
                    'Rp ${grandTotal.toStringAsFixed(0)}',
                    style: AppTextStyles.cardTitle
                        .copyWith(color: const Color(0xFFFF6B00)),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              PrimaryButton(
                text: _pendingBooking != null
                    ? 'Konfirmasi Pesanan & Reservasi'
                    : 'Konfirmasi Pembayaran',
                onPressed: () {
                  Navigator.pop(context);
                  _onConfirmOrder(orderData);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    int totalItems =
    menuList.fold(0, (sum, item) => sum + (item['qty'] as int));
    double subtotal = menuList.fold(
        0.0, (sum, item) => sum + (item['price'] * item['qty']));
    double tax = subtotal * 0.10;
    double service = subtotal > 0 ? 5000.0 : 0.0;
    double grandTotal = subtotal + tax + service;

    final bool isFullBooked = _isFullBooked;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 220,
            pinned: true,
            backgroundColor: const Color(0xFFFF6B00),
            flexibleSpace: FlexibleSpaceBar(
              background: Image.asset(
                widget.restaurant['image'],
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Container(
                  color: Colors.grey[300],
                  child: const Center(
                      child: Icon(Icons.restaurant,
                          size: 64, color: Colors.grey)),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          widget.restaurant['name'],
                          style: AppTextStyles.heading1,
                        ),
                      ),
                      Row(
                        children: [
                          const Icon(Icons.star,
                              color: Colors.amber, size: 20),
                          const SizedBox(width: 4),
                          Text(
                            widget.restaurant['rating'],
                            style: AppTextStyles.cardTitle,
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${widget.restaurant['category']} • ${widget.restaurant['price']}',
                    style: AppTextStyles.caption,
                  ),
                  const Divider(height: 32),
                  if (_pendingBooking != null) ...[
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      margin: const EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        color: Colors.orange.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                            color: Colors.orange.withValues(alpha: 0.3)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Reservasi meja: ${_pendingBooking!['date']} pukul ${_pendingBooking!['time']} • ${_pendingBooking!['guests']} orang',
                            style: AppTextStyles.bodyBold,
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Pilih menu lalu tekan tombol pesan. Reservasi baru tersimpan bersama pesananmu.',
                            style: AppTextStyles.caption,
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              TextButton(
                                onPressed: () =>
                                    setState(() => _pendingBooking = null),
                                child: const Text('Batalkan reservasi',
                                    style: TextStyle(color: Colors.red)),
                              ),
                              TextButton(
                                onPressed: () async {
                                  final booking = _pendingBooking!;
                                  final ok =
                                  await _saveTransaction(booking: booking);
                                  if (ok) {
                                    _pendingBooking = null;
                                    _finish(
                                        'Reservasi berhasil disimpan ke riwayat!');
                                  }
                                },
                                child: const Text('Simpan reservasi saja'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                  const Text('Menu Pilihan', style: AppTextStyles.heading2),
                  const SizedBox(height: 12),
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: menuList.length,
                    itemBuilder: (context, index) {
                      final menu = menuList[index];
                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.grey.withValues(alpha: 0.08),
                              spreadRadius: 1,
                              blurRadius: 4,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(menu['name'],
                                      style: AppTextStyles.bodyBold),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Rp ${menu['price']}',
                                    style: AppTextStyles.bodyBold.copyWith(
                                        color: const Color(0xFFFF6B00)),
                                  ),
                                ],
                              ),
                            ),
                            Row(
                              children: [
                                if (menu['qty'] > 0) ...[
                                  IconButton(
                                    icon: const Icon(
                                        Icons.remove_circle_outline,
                                        color: Colors.red),
                                    onPressed: () => _updateQty(index, -1),
                                  ),
                                  Text('${menu['qty']}',
                                      style: AppTextStyles.cardTitle),
                                ],
                                IconButton(
                                  icon: const Icon(Icons.add_circle,
                                      color: Color(0xFFFF6B00)),
                                  onPressed: () => _updateQty(index, 1),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 24),
                  PrimaryButton(
                    text: totalItems == 0
                        ? 'Pilih Menu Terlebih Dahulu'
                        : 'Pesan Sekarang ($totalItems Item - Rp ${grandTotal.toStringAsFixed(0)})',
                    onPressed: totalItems == 0
                        ? null
                        : () {
                      _showOrderReceipt(context, menuList, grandTotal,
                          subtotal, tax, service);
                    },
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor:
                      isFullBooked ? Colors.red : const Color(0xFFFF6B00),
                      side: BorderSide(
                        color:
                        isFullBooked ? Colors.red : const Color(0xFFFF6B00),
                      ),
                      minimumSize: const Size(double.infinity, 50),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    icon: Icon(isFullBooked ? Icons.block : Icons.event_seat),
                    label: Text(
                      isFullBooked
                          ? 'Restoran Sedang Full Booked'
                          : 'Buat Reservasi Meja Sekarang',
                      style: AppTextStyles.button.copyWith(
                        color:
                        isFullBooked ? Colors.red : const Color(0xFFFF6B00),
                      ),
                    ),
                    onPressed: isFullBooked ? null : _startBookingFlow,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}