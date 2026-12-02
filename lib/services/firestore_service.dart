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

  Future<void> addRestaurant(RestaurantMap data) async {
    final map = {...data}..remove('id');

    // Cari nomor resto_XX tertinggi, lalu pakai nomor berikutnya
    final snap = await _col.get();
    int maxNum = 0;
    for (final d in snap.docs) {
      final m = RegExp(r'^resto_(\d+)$').firstMatch(d.id);
      if (m != null) {
        final n = int.parse(m.group(1)!);
        if (n > maxNum) maxNum = n;
      }
    }

    final newId = 'resto_${(maxNum + 1).toString().padLeft(2, '0')}';
    await _col.doc(newId).set(map);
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