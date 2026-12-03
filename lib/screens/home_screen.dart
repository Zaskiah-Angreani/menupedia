import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/restaurant_store.dart';
import '../services/firestore_service.dart';
import '../widgets/app_text_styles.dart';
import '../widgets/featured_restaurant_slider.dart';
import '../widgets/restaurant_card.dart';
import 'detail_restaurant_screen.dart';
import 'reservation_history_screen.dart';
import 'profile_screen.dart';
import 'agent_nyamnyam_screen.dart';

typedef ReservationItem = Map<String, dynamic>;
typedef RestaurantItem = Map<String, dynamic>;

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _firestore = FirestoreService();
  late final Stream<List<RestaurantItem>> _restaurantsStream =
      _firestore.streamRestaurants();

  String selectedCategory = 'Semua';
  String searchQuery = '';
  List<RestaurantItem> _latestRestaurants = const [];

  final List<String> categories = [
    'Semua',
    'Nusantara',
    'Western',
    'Asian',
    'Healthy',
  ];

  // Reservasi lokal masih dipakai dashboard admin resto (dipindah di tahap berikutnya)
  List<ReservationItem> get globalReservations => RestaurantStore.reservations;

  void _openAgentNyamnyam() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AgentNyamnyamScreen(
          restaurants: _latestRestaurants,
        ),
      ),
    );
  }

  void _openReservationHistory() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const ReservationHistoryScreen(),
      ),
    );
  }

  void _openDetailRestaurant(RestaurantItem restaurant) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DetailRestaurantScreen(
          restaurant: restaurant,
          onReservationAdded: (newReservation) {
            setState(() {
              globalReservations.add(newReservation);
            });
          },
          onNavigateToHistory: _openReservationHistory,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        title: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: const Color(0xFFFF6B00).withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.restaurant_menu_rounded,
                color: Color(0xFFFF6B00),
                size: 20,
              ),
            ),
            const SizedBox(width: 10),
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'MenuPedia',
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.bitter(
                      fontSize: 21,
                      fontWeight: FontWeight.w800,
                      color: Colors.black87,
                      height: 1.1,
                    ),
                  ),
                  Text(
                    'Medan, Sumatera Utara',
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.caption.copyWith(
                      fontSize: 10.5,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: const Color(0xFFFF6B00).withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.smart_toy_rounded,
                color: Color(0xFFFF6B00),
                size: 20,
              ),
            ),
            tooltip: 'Agent Nyamnyam',
            onPressed: _openAgentNyamnyam,
          ),
          IconButton(
            icon: const Icon(Icons.history, color: Colors.black87),
            tooltip: 'Riwayat Reservasi',
            onPressed: _openReservationHistory,
          ),
          IconButton(
            icon: const Icon(Icons.person, color: Colors.black87),
            tooltip: 'Profil Saya',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ProfileScreen()),
              );
            },
          ),
        ],
      ),
      body: StreamBuilder<List<RestaurantItem>>(
        stream: _restaurantsStream,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final restaurants = snapshot.data!;
          _latestRestaurants = restaurants;
          final filteredRestaurants = restaurants.where((item) {
            final matchesCategory = selectedCategory == 'Semua' ||
                item['category'].toString().trim().toLowerCase() ==
                    selectedCategory.trim().toLowerCase();
            final matchesSearch = item['name']
                .toString()
                .toLowerCase()
                .contains(searchQuery.toLowerCase());
            return matchesCategory && matchesSearch;
          }).toList();

          final sliderRestaurants =
              filteredRestaurants.isNotEmpty ? filteredRestaurants : restaurants;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(color: Colors.grey.shade200),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.03),
                        blurRadius: 10,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: TextField(
                    onChanged: (value) => setState(() => searchQuery = value),
                    style: AppTextStyles.body,
                    decoration: const InputDecoration(
                      hintText: 'Cari restoran atau kafe di Medan...',
                      hintStyle: AppTextStyles.caption,
                      prefixIcon: Icon(Icons.search, color: Colors.grey),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  height: 40,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: categories.length,
                    itemBuilder: (context, index) {
                      final cat = categories[index];
                      final isSelected = selectedCategory == cat;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8.0),
                        child: ChoiceChip(
                          label: Text(cat),
                          selected: isSelected,
                          showCheckmark: false,
                          selectedColor: const Color(0xFFFF6B00),
                          backgroundColor: Colors.white,
                          side: BorderSide(
                            color: isSelected
                                ? const Color(0xFFFF6B00)
                                : Colors.grey.shade300,
                          ),
                          shape: const StadiumBorder(),
                          labelStyle: AppTextStyles.body.copyWith(
                            color: isSelected ? Colors.white : Colors.black87,
                            fontWeight: isSelected
                                ? FontWeight.w600
                                : FontWeight.normal,
                          ),
                          onSelected: (selected) {
                            setState(() => selectedCategory = cat);
                          },
                        ),
                      );
                    },
                  ),
                ),
                if (sliderRestaurants.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  FeaturedRestaurantSlider(
                    restaurants: sliderRestaurants,
                    onTapRestaurant: _openDetailRestaurant,
                  ),
                ],
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Restoran Populer',
                        style: AppTextStyles.heading2),
                    Text('${filteredRestaurants.length} tempat',
                        style: AppTextStyles.caption),
                  ],
                ),
                const SizedBox(height: 10),
                filteredRestaurants.isEmpty
                    ? const Center(
                        child: Padding(
                          padding: EdgeInsets.all(32.0),
                          child: Text('Restoran tidak ditemukan.',
                              style: AppTextStyles.caption),
                        ),
                      )
                    : ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: filteredRestaurants.length,
                        itemBuilder: (context, index) {
                          final restaurant = filteredRestaurants[index];
                          return RestaurantCard(
                            restaurant: restaurant,
                            onTap: () => _openDetailRestaurant(restaurant),
                          );
                        },
                      ),
              ],
            ),
          );
        },
      ),
    );
  }
}
