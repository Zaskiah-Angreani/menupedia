import 'package:flutter/material.dart';
import 'app_text_styles.dart';
import 'status_badge.dart';

class ReservationCard extends StatelessWidget {
  final Map<String, dynamic> reservation;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const ReservationCard({
    super.key,
    required this.reservation,
    required this.onEdit,
    required this.onDelete,
  });

  String get _status => reservation['status']?.toString() ?? 'Pending';
  String get _type => reservation['type']?.toString() ?? 'booking';
  bool get _hasBooking => _type != 'order';
  bool get _hasOrder => _type != 'booking';

  String get _typeLabel {
    switch (_type) {
      case 'order':
        return 'Pesanan Makanan';
      case 'booking_order':
        return 'Reservasi + Pesanan';
      default:
        return 'Reservasi Meja';
    }
  }

  // Selisih hari antara tanggal reservasi dan hari ini (null kalau tidak ada tanggal)
  int? get _daysFromToday {
    final raw = reservation['rawDate'];
    if (raw is! DateTime) return null;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return DateTime(raw.year, raw.month, raw.day).difference(today).inDays;
  }

  bool get _isPastDate => (_daysFromToday ?? 0) < 0;

  // Edit: hanya reservasi meja yang masih Pending dan tanggalnya minimal besok
  bool get _canEdit {
    final days = _daysFromToday;
    return _hasBooking && _status == 'Pending' && days != null && days >= 1;
  }

  // Hapus/batalkan: boleh, kecuali reservasi untuk hari ini
  bool get _canDelete => _daysFromToday != 0;

  String get _deleteLabel =>
      (_isPastDate || _status != 'Pending') ? 'Hapus' : 'Batalkan';

  Widget _orderItemsSection() {
    final items = (reservation['items'] as List?) ?? [];
    final total = (reservation['total'] as num?) ?? 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final it in items)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 2.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text('${it['qty']}x ${it['name']}',
                      style: AppTextStyles.body),
                ),
                Text('Rp ${(it['price'] * it['qty']).toStringAsFixed(0)}',
                    style: AppTextStyles.bodyBold),
              ],
            ),
          ),
        const Divider(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Total (termasuk pajak & layanan)',
                style: AppTextStyles.caption),
            Text(
              'Rp ${total.toStringAsFixed(0)}',
              style: AppTextStyles.bodyBold
                  .copyWith(color: const Color(0xFFFF6B00)),
            ),
          ],
        ),
      ],
    );
  }

  void _showTicketDetailDialog(BuildContext context) {
    final String status = _status;
    final String queueCode = reservation['queueCode']?.toString() ?? '-';
    final String rejectReason = reservation['rejectReason']?.toString() ?? '';

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.confirmation_number, color: Color(0xFFFF6B00)),
            SizedBox(width: 8),
            Expanded(
              child: Text('Bukti Reservasi Meja', style: AppTextStyles.heading2),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.orange.shade50,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.orange.shade200),
                ),
                child: Column(
                  children: [
                    const Text('KODE ANTRIAN / BOOKING',
                        style: AppTextStyles.caption),
                    const SizedBox(height: 4),
                    Text(
                      queueCode,
                      style: AppTextStyles.heading1.copyWith(
                        color: const Color(0xFFFF6B00),
                        letterSpacing: 1.5,
                      ),
                    ),
                    const SizedBox(height: 8),
                    StatusBadge(status: status),
                  ],
                ),
              ),
              const Divider(height: 24),
              _detailRow('Restoran', reservation['restaurantName'].toString()),
              _detailRow('Jenis', _typeLabel),
              _detailRow('Nama Pemesan', reservation['name'].toString()),
              if (_hasBooking) ...[
                _detailRow('Tanggal', reservation['date'].toString()),
                _detailRow('Jam', '${reservation['time']} WIB'),
                _detailRow('Jumlah Orang', '${reservation['guests']} Orang'),
              ],
              if (reservation['notes'] != null &&
                  reservation['notes'].toString().isNotEmpty)
                _detailRow('Catatan', reservation['notes'].toString()),
              if (_hasOrder) ...[
                const Divider(height: 20),
                const Text('Pesanan', style: AppTextStyles.bodyBold),
                const SizedBox(height: 6),
                _orderItemsSection(),
              ],
              if (status == 'Rejected' && rejectReason.isNotEmpty) ...[
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'Alasan Penolakan: $rejectReason',
                    style: AppTextStyles.caption.copyWith(
                      color: Colors.red.shade800,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 12),
              const Text(
                '*Tunjukkan kode antrian ini kepada petugas restoran saat tiba di lokasi.',
                style: AppTextStyles.caption,
              ),
            ],
          ),
        ),
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFF6B00),
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(context),
            child: const Text('Tutup', style: AppTextStyles.button),
          ),
        ],
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text('$label:', style: AppTextStyles.caption),
          ),
          Expanded(
            child: Text(value, style: AppTextStyles.bodyBold),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final String status = _status;
    final String rejectReason = reservation['rejectReason']?.toString() ?? '';
    final String queueCode = reservation['queueCode']?.toString() ?? '-';

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        reservation['restaurantName'].toString(),
                        style: AppTextStyles.cardTitle.copyWith(
                          color: const Color(0xFFFF6B00),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '$_typeLabel • Kode: $queueCode',
                        style: AppTextStyles.caption.copyWith(
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                    ],
                  ),
                ),
                StatusBadge(status: status),
              ],
            ),
            const Divider(height: 20),
            Row(
              children: [
                const Icon(Icons.person, size: 16, color: Colors.grey),
                const SizedBox(width: 8),
                Text('Pemesan: ${reservation['name']}',
                    style: AppTextStyles.body),
              ],
            ),
            if (_hasBooking) ...[
              const SizedBox(height: 6),
              Row(
                children: [
                  const Icon(Icons.group, size: 16, color: Colors.grey),
                  const SizedBox(width: 8),
                  Text('Jumlah Kursi: ${reservation['guests']} Orang',
                      style: AppTextStyles.body),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  const Icon(Icons.calendar_today,
                      size: 16, color: Colors.grey),
                  const SizedBox(width: 8),
                  Text(
                      'Waktu: ${reservation['date']} pukul ${reservation['time']}',
                      style: AppTextStyles.body),
                ],
              ),
            ],
            if (_hasOrder) ...[
              const SizedBox(height: 10),
              const Text('Pesanan:', style: AppTextStyles.bodyBold),
              const SizedBox(height: 4),
              _orderItemsSection(),
            ],
            if (reservation['notes'] != null &&
                reservation['notes'].toString().isNotEmpty) ...[
              const SizedBox(height: 6),
              Row(
                children: [
                  const Icon(Icons.note, size: 16, color: Colors.grey),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Catatan: ${reservation['notes']}',
                      style: AppTextStyles.caption.copyWith(
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
                ],
              ),
            ],
            if (status == 'Rejected' && rejectReason.isNotEmpty) ...[
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'Alasan Penolakan: $rejectReason',
                  style: AppTextStyles.caption.copyWith(
                    color: Colors.red.shade800,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ),
            ],
            const SizedBox(height: 16),
            if (!_canDelete)
              Padding(
                padding: const EdgeInsets.only(bottom: 8.0),
                child: Text(
                  '*Reservasi hari ini sudah melewati batas H-1 (tidak dapat dibatalkan)',
                  style: AppTextStyles.caption.copyWith(
                    color: Colors.red,
                    fontSize: 11,
                  ),
                ),
              ),
            Wrap(
              alignment: WrapAlignment.end,
              spacing: 8,
              runSpacing: 8,
              children: [
                OutlinedButton.icon(
                  onPressed: () => _showTicketDetailDialog(context),
                  icon: const Icon(Icons.receipt_long, size: 16),
                  label: Text('Detail Bukti', style: AppTextStyles.bodyBold),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFFFF6B00),
                    side: const BorderSide(color: Color(0xFFFF6B00)),
                  ),
                ),
                if (_canEdit)
                  OutlinedButton.icon(
                    onPressed: onEdit,
                    icon: const Icon(Icons.edit, size: 16),
                    label: Text('Edit', style: AppTextStyles.bodyBold),
                    style:
                    OutlinedButton.styleFrom(foregroundColor: Colors.blue),
                  ),
                if (_canDelete)
                  OutlinedButton.icon(
                    onPressed: onDelete,
                    icon: const Icon(Icons.delete, size: 16),
                    label: Text(_deleteLabel, style: AppTextStyles.bodyBold),
                    style:
                    OutlinedButton.styleFrom(foregroundColor: Colors.red),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}