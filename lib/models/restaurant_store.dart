typedef RestaurantMap = Map<String, dynamic>;
typedef ReservationMap = Map<String, dynamic>;

class RestaurantStore {
  // Pemetaan otomatis email resto1@menupedia.com -> resto_01, resto2@menupedia.com -> resto_02, dst.
  static String? getRestaurantIdFromEmail(String email) {
    final cleanEmail = email.trim().toLowerCase();
    final match = RegExp(r'^resto(\d+)@menupedia\.com$').firstMatch(cleanEmail);
    if (match == null) return null;
    final number = int.tryParse(match.group(1) ?? '');
    if (number == null || number < 1 || number > 99) return null;
    return 'resto_${number.toString().padLeft(2, '0')}';
  }

  static RestaurantMap? getRestaurantById(String id) {
    try {
      return restaurants.firstWhere((r) => r['id'] == id);
    } catch (_) {
      return null;
    }
  }

  // Penyimpanan bersama seluruh reservasi lintas User & Admin Resto
  static final List<ReservationMap> reservations = [];

  static final List<RestaurantMap> restaurants = [
    {
      'id': 'resto_01',
      'name': 'Soto Medan Kesawan',
      'category': 'Nusantara',
      'price': 'Rp25k - Rp50k',
      'rating': '4.8',
      'image': 'assets/images/sotokesawan2.jpg',
      'isFullBooked': false,
      'menus': [
        {'name': 'Soto Udang Kesawan', 'price': 35000},
        {'name': 'Soto Daging Sapi', 'price': 32000},
        {'name': 'Soto Ayam Kampung', 'price': 28000},
        {'name': 'Es Teh Manis', 'price': 5000},
        {'name': 'Teh Tawar Hangat', 'price': 3000},
      ],
    },
    {
      'id': 'resto_02',
      'name': 'Bihun Bebek Asie Medan',
      'category': 'Nusantara',
      'price': 'Rp40k - Rp95k',
      'rating': '4.9',
      'image': 'assets/images/bihunbebek.jpg',
      'isFullBooked': false,
      'menus': [
        {'name': 'Bihun Bebek Kuah Herbal Spesial', 'price': 75000},
        {'name': 'Bihun Bebek Setengah Porsi', 'price': 45000},
        {'name': 'Sup Daging Bebek Polos', 'price': 70000},
        {'name': 'Teh Manis Hangat', 'price': 5000},
        {'name': 'Air Mineral', 'price': 5000},
      ],
    },
    {
      'id': 'resto_03',
      'name': 'Tip Top Restaurant Medan',
      'category': 'Western',
      'price': 'Rp40k - Rp120k',
      'rating': '4.7',
      'image': 'assets/images/tiptop.png',
      'isFullBooked': false,
      'menus': [
        {'name': 'Biterballen Klasik Tip Top', 'price': 45000},
        {'name': 'Oxtail Soup (Sup Buntut Sapi)', 'price': 95000},
        {'name': 'Chicken Steak Classic', 'price': 65000},
        {'name': 'Es Soda Gembira', 'price': 25000},
        {'name': 'Lemon Tea', 'price': 18000},
      ],
    },
    {
      'id': 'resto_04',
      'name': 'The Stage Cafe & Resto Medan',
      'category': 'Western',
      'price': 'Rp30k - Rp90k',
      'rating': '4.6',
      'image': 'assets/images/thestage.jpg',
      'isFullBooked': false,
      'menus': [
        {'name': 'Mushroom Cream Soup', 'price': 35000},
        {'name': 'Aglio Olio Smoked Beef', 'price': 48000},
        {'name': 'Chicken Parmigiana', 'price': 62000},
        {'name': 'Lychee Tea Refreshment', 'price': 25000},
        {'name': 'Mineral Water', 'price': 8000},
      ],
    },
    {
      'id': 'resto_05',
      'name': 'Ta Wan Restaurant Sun Plaza Medan',
      'category': 'Asian',
      'price': 'Rp30k - Rp85k',
      'rating': '4.8',
      'image': 'assets/images/tawan.webp',
      'isFullBooked': false,
      'menus': [
        {'name': 'Bubur Spesial Century Egg & Ayam', 'price': 35000},
        {'name': 'Mie Hongkong Daging Sapi', 'price': 52000},
        {'name': 'Udang Goreng Tepung Asam Manis', 'price': 68000},
        {'name': 'Chinese Tea (Pot)', 'price': 15000},
        {'name': 'Es Jeruk Mandarin', 'price': 22000},
      ],
    },
    {
      'id': 'resto_06',
      'name': 'Gyukaku Japanese BBQ Medan',
      'category': 'Asian',
      'price': 'Rp150k - Rp350k',
      'rating': '4.9',
      'image': 'assets/images/gyukaku.jpg',
      'isFullBooked': false,
      'menus': [
        {'name': 'Standard Buffet Package', 'price': 238000},
        {'name': 'Gyu-Kaku Karubi (Beef)', 'price': 65000},
        {'name': 'King Karubi', 'price': 85000},
        {'name': 'Ocha Cold Refill', 'price': 15000},
        {'name': 'Lemonade Squash', 'price': 28000},
      ],
    },
    {
      'id': 'resto_07',
      'name': 'Re Juve Healthy Bar Medan',
      'category': 'Healthy',
      'price': 'Rp40k - Rp85k',
      'rating': '4.8',
      'image': 'assets/images/rejuve.jpg',
      'isFullBooked': false,
      'menus': [
        {'name': 'Glory Green Cold-Pressed Juice', 'price': 55000},
        {'name': 'Iis Happy Green Juice', 'price': 55000},
        {'name': 'Ultimate Golden Clarify', 'price': 60000},
        {'name': 'Tropical Turmeric Shot', 'price': 30000},
        {'name': 'Detox Green Water', 'price': 35000},
      ],
    },
    {
      'id': 'resto_08',
      'name': 'Suisse Bakery & Cafe Medan',
      'category': 'Healthy',
      'price': 'Rp15k - Rp50k',
      'rating': '4.7',
      'image': 'assets/images/tabona.jpg',
      'isFullBooked': false,
      'menus': [
        {'name': 'Whole Wheat Bread Loaf', 'price': 28000},
        {'name': 'Chicken Salad Sandwich Wheat', 'price': 35000},
        {'name': 'Avocado Toast Whole Grain', 'price': 38000},
        {'name': 'Fresh Carrot Juice', 'price': 22000},
        {'name': 'Mineral Water Organic', 'price': 8000},
      ],
    },
    {
      'id': 'resto_09',
      'name': 'Lontong Kak Lin Medan',
      'category': 'Nusantara',
      'price': 'Rp15k - Rp35k',
      'rating': '4.8',
      'image': 'assets/images/lontong.jpg',
      'isFullBooked': false,
      'menus': [
        {'name': 'Lontong Sayur Komplit Medan', 'price': 22000},
        {'name': 'Lontong Pecel Lele/Ayam', 'price': 25000},
        {'name': 'Nasi Sayur Medan', 'price': 20000},
        {'name': 'Es Jeruk Peras Murni', 'price': 8000},
        {'name': 'Kopi Hitam Tradisional', 'price': 10000},
      ],
    },
    {
      'id': 'resto_10',
      'name': 'Merdeka Walk Bistro',
      'category': 'Western',
      'price': 'Rp35k - Rp100k',
      'rating': '4.6',
      'image': 'assets/images/merdekawalk.jpg',
      'isFullBooked': false,
      'menus': [
        {'name': 'Sirloin Steak Lokal', 'price': 85000},
        {'name': 'Chicken Cordon Bleu', 'price': 65000},
        {'name': 'Spaghetti Bolognese', 'price': 50000},
        {'name': 'Milkshake Chocolate', 'price': 30000},
        {'name': 'Mineral Water', 'price': 7000},
      ],
    },
  ];
}