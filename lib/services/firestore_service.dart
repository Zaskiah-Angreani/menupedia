import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/restaurant_store.dart';
import 'dart:math';

class FirestoreService {
  final _col = FirebaseFirestore.instance.collection('restaurants');

  Stream<List<RestaurantMap>> streamRestaurants() =>
      _col.snapshots().map((s) {
        final list = s.docs.map((d) => {...d.data(), 'id': d.id}).toList();
        list.sort((a, b) => (a['id'] as String).compareTo(b['id'] as String));
        return list;
      });

  Stream<RestaurantMap?> streamRestaurant(String id) =>
      _col.doc(id).snapshots().map(
              (d) => d.exists ? {...d.data()!, 'id': d.id} : null);

  /// Menghitung format range harga (contoh: 'Rp5k - Rp35k') dari daftar menu.
  static String calculatePriceRange(List<RestaurantMap> menus) {
    final prices = menus
        .map((m) => m['price'])
        .whereType<num>()
        .map((p) => p.toInt())
        .where((p) => p > 0)
        .toList();

    if (prices.isEmpty) return 'Rp15k';

    prices.sort();
    final minPrice = prices.first;
    final maxPrice = prices.last;

    String formatPrice(int value) {
      if (value < 1000) return 'Rp$value';
      if (value % 1000 == 0) return 'Rp${value ~/ 1000}k';
      final formatted = (value / 1000).toStringAsFixed(1);
      return 'Rp${formatted.endsWith('.0') ? formatted.substring(0, formatted.length - 2) : formatted}k';
    }

    if (minPrice == maxPrice) return formatPrice(minPrice);
    return '${formatPrice(minPrice)} - ${formatPrice(maxPrice)}';
  }

  static String formatRestaurantId(int number) =>
      'resto_${number.toString().padLeft(2, '0')}';

  Future<int> getNextRestaurantNumber() async {
    final snap = await _col.get();
    int maxNum = 0;
    for (final d in snap.docs) {
      final m = RegExp(r'^resto_(\d+)$').firstMatch(d.id);
      if (m != null) {
        final n = int.parse(m.group(1)!);
        if (n > maxNum) maxNum = n;
      }
    }
    return maxNum + 1;
  }

  Future<String> addRestaurant(RestaurantMap data, {String? customId}) async {
    final map = {...data}..remove('id');
    final newId = customId ?? formatRestaurantId(await getNextRestaurantNumber());
    await _col.doc(newId).set(map);
    return newId;
  }

  Future<void> updateRestaurant(String id, RestaurantMap data) {
    final map = {...data}..remove('id');
    return _col.doc(id).update(map);
  }

  Future<void> deleteRestaurant(String id) => _col.doc(id).delete();

  Future<void> setFullBooked(String id, bool value) =>
      _col.doc(id).update({'isFullBooked': value});

  Future<void> seedRestaurants() async {
    final batch = FirebaseFirestore.instance.batch();
    for (final r in RestaurantStore.restaurants) {
      final map = {...r}..remove('id');
      batch.set(_col.doc(r['id'] as String), map);
    }
    await batch.commit();
  }

  static String generateQueueCode(String restaurantId, {String prefix = 'MP'}) {
    final shortId = restaurantId.replaceAll('resto_', '');
    final randomNum = 1000 + Random().nextInt(9000);
    return '$prefix-$shortId-$randomNum';
  }

  final _resCol = FirebaseFirestore.instance.collection('reservations');

  ReservationMap _reservationFromDoc(
      QueryDocumentSnapshot<Map<String, dynamic>> d) {
    final m = <String, dynamic>{...d.data(), 'id': d.id};
    final raw = m['rawDate'];
    if (raw is Timestamp) m['rawDate'] = raw.toDate();
    return m;
  }

  Future<String> addReservation(ReservationMap data) async {
    final map = {...data}..remove('id');
    final doc = await _resCol.add(map);
    return doc.id;
  }

  // Riwayat milik satu user (diurutkan terbaru di atas)
  Stream<List<ReservationMap>> streamUserReservations(String userId) =>
      _resCol.where('userId', isEqualTo: userId).snapshots().map((s) {
        final list = s.docs.map(_reservationFromDoc).toList();
        list.sort((a, b) => ((b['createdAt'] as int?) ?? 0)
            .compareTo((a['createdAt'] as int?) ?? 0));
        return list;
      });

  // Reservasi masuk untuk satu restoran, urutan FIFO (dipakai di langkah berikutnya)
  Stream<List<ReservationMap>> streamRestaurantReservations(
      String restaurantId) =>
      _resCol.where('restaurantId', isEqualTo: restaurantId).snapshots().map((s) {
        final list = s.docs.map(_reservationFromDoc).toList();
        list.sort((a, b) => ((a['createdAt'] as int?) ?? 0)
            .compareTo((b['createdAt'] as int?) ?? 0));
        return list;
      });

  Future<void> updateReservation(String id, Map<String, dynamic> data) =>
      _resCol.doc(id).update(data);

  Future<void> deleteReservation(String id) => _resCol.doc(id).delete();

  Future<void> setReservationStatus(String id, String status,
      {String reason = ''}) {
    final data = <String, dynamic>{'status': status};
    if (reason.isNotEmpty) data['rejectReason'] = reason;
    return _resCol.doc(id).update(data);
  }
}