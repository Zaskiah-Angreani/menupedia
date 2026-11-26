import 'package:flutter/material.dart';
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

  void _showOrderReceipt(
      BuildContext context,
      List<MenuItem> items,
      double grandTotal,
      double subtotal,
      double tax,
      double service) {
    final orderedItems = items.where((item) => item['qty'] > 0).toList();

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
                text: 'Konfirmasi Pembayaran',
                onPressed: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Pesanan berhasil dibuat!')),
                  );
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

    final bool isFullBooked =
        (widget.restaurant['isFullBooked'] as bool?) ?? false;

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
                    onPressed: isFullBooked
                        ? null
                        : () async {
                            final hasilReservasi = await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => ReservationFormScreen(
                                  restaurant: widget.restaurant,
                                ),
                              ),
                            );

                            if (hasilReservasi != null) {
                              widget.onReservationAdded(hasilReservasi);

                              if (!context.mounted) return;

                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                      'Reservasi berhasil disimpan ke riwayat!'),
                                  backgroundColor: Colors.green,
                                ),
                              );

                              Navigator.pop(context);
                              widget.onNavigateToHistory();
                            }
                          },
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