import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/restaurant_store.dart';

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

  Future<void> addRestaurant(RestaurantMap data) {
    final map = {...data}..remove('id');
    return _col.add(map);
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
}