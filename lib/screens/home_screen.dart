import 'package:flutter/material.dart';
import '../models/restaurant_store.dart';
import '../services/firestore_service.dart';
import '../widgets/app_text_styles.dart';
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Lokasi Pengiriman', style: AppTextStyles.caption),
            Row(
              children: [
                Flexible(
                  child: Text(
                    'Medan, Sumatera Utara',
                    style: AppTextStyles.cardTitle,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Icon(Icons.keyboard_arrow_down, color: Colors.black),
              ],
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

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  onChanged: (value) => setState(() => searchQuery = value),
                  style: AppTextStyles.body,
                  decoration: InputDecoration(
                    hintText: 'Cari restoran atau kafe di Medan...',
                    hintStyle: AppTextStyles.caption,
                    prefixIcon: const Icon(Icons.search, color: Colors.grey),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                const Text('Kategori', style: AppTextStyles.heading2),
                const SizedBox(height: 10),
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
                          selectedColor: const Color(0xFFFF6B00),
                          labelStyle: AppTextStyles.body.copyWith(
                            color: isSelected ? Colors.white : Colors.black,
                          ),
                          onSelected: (selected) {
                            setState(() => selectedCategory = cat);
                          },
                        ),
                      );
                    },
                  ),
                ),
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
                      onTap: () {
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
                              onNavigateToHistory:
                              _openReservationHistory,
                            ),
                          ),
                        );
                      },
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