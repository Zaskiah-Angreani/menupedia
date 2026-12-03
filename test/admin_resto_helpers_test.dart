import 'package:flutter_test/flutter_test.dart';
import 'package:menupedia/services/auth_service.dart';
import 'package:menupedia/services/firestore_service.dart';

void main() {
  group('Admin Resto credentials & price range helpers', () {
    test('buildAdminRestoEmail menghasilkan format nama@menupedia.com', () {
      expect(
        AuthService.buildAdminRestoEmail('Ayam Nusantara'),
        'ayamnusantara@menupedia.com',
      );
      expect(
        AuthService.buildAdminRestoEmail('Soto Medan - Kesawan!'),
        'sotomedankesawan@menupedia.com',
      );
      expect(
        AuthService.buildAdminRestoEmail('---', fallbackNumber: 11),
        'resto11@menupedia.com',
      );
    });

    test('buildAdminRestoPassword dan formatRestaurantId sesuai nomor resto', () {
      expect(FirestoreService.formatRestaurantId(11), 'resto_11');
      expect(FirestoreService.formatRestaurantId(12), 'resto_12');
      expect(AuthService.buildAdminRestoPassword(11), 'adminresto11');
      expect(AuthService.buildAdminRestoPassword(12), 'adminresto12');
    });

    test('calculatePriceRange menghitung rentang harga sesuai menu', () {
      expect(
        FirestoreService.calculatePriceRange([
          {'name': 'Ayam Bakar', 'price': 28000},
          {'name': 'Es Teh', 'price': 5000},
          {'name': 'Paket Komplit', 'price': 45000},
        ]),
        'Rp5k - Rp45k',
      );

      expect(
        FirestoreService.calculatePriceRange([
          {'name': 'Paket Tunggal', 'price': 25000},
        ]),
        'Rp25k',
      );

      expect(
        FirestoreService.calculatePriceRange([
          {'name': 'Snack', 'price': 12500},
          {'name': 'Minuman', 'price': 8000},
        ]),
        'Rp8k - Rp12.5k',
      );
    });
  });
}
