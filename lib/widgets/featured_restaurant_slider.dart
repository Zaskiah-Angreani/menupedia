import 'dart:async';
import 'package:flutter/material.dart';
import 'app_text_styles.dart';

class FeaturedRestaurantSlider extends StatefulWidget {
  final List<Map<String, dynamic>> restaurants;
  final void Function(Map<String, dynamic> restaurant) onTapRestaurant;

  const FeaturedRestaurantSlider({
    super.key,
    required this.restaurants,
    required this.onTapRestaurant,
  });

  @override
  State<FeaturedRestaurantSlider> createState() =>
      _FeaturedRestaurantSliderState();
}

class _FeaturedRestaurantSliderState extends State<FeaturedRestaurantSlider> {
  final PageController _pageController = PageController();
  Timer? _autoSlideTimer;
  int _currentPage = 0;

  List<Map<String, dynamic>> get _featuredRestaurants =>
      widget.restaurants.take(6).toList();

  @override
  void initState() {
    super.initState();
    _autoSlideTimer = Timer.periodic(const Duration(seconds: 4), (_) {
      final items = _featuredRestaurants;
      if (!mounted || !_pageController.hasClients || items.length <= 1) return;
      final nextPage = (_currentPage + 1) % items.length;
      _pageController.animateToPage(
        nextPage,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
    });
  }

  @override
  void didUpdateWidget(covariant FeaturedRestaurantSlider oldWidget) {
    super.didUpdateWidget(oldWidget);
    final maxIdx = _featuredRestaurants.length - 1;
    if (maxIdx >= 0 && _currentPage > maxIdx) {
      _currentPage = 0;
      if (_pageController.hasClients) {
        _pageController.jumpToPage(0);
      }
    }
  }

  @override
  void dispose() {
    _autoSlideTimer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final items = _featuredRestaurants;
    if (items.isEmpty) return const SizedBox.shrink();

    return Column(
      children: [
        Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.bottomCenter,
          children: [
            SizedBox(
              height: 192,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: items.length,
                  onPageChanged: (index) {
                    setState(() => _currentPage = index);
                  },
                  itemBuilder: (context, index) {
                    final resto = items[index];
                    final name = resto['name']?.toString() ?? 'Restoran';
                    final category = resto['category']?.toString() ?? '';
                    final price = resto['price']?.toString() ?? '';
                    final rating = resto['rating']?.toString() ?? '4.5';
                    final image = resto['image']?.toString() ??
                        'assets/images/tiptop.png';

                    return GestureDetector(
                      onTap: () => widget.onTapRestaurant(resto),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          Image.asset(
                            image,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) =>
                                Container(
                              color: Colors.orange.shade100,
                              child: const Center(
                                child: Icon(
                                  Icons.restaurant,
                                  size: 56,
                                  color: Color(0xFFFF6B00),
                                ),
                              ),
                            ),
                          ),
                          DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.centerLeft,
                                end: Alignment.centerRight,
                                colors: [
                                  Colors.black.withValues(alpha: 0.78),
                                  Colors.black.withValues(alpha: 0.45),
                                  Colors.black.withValues(alpha: 0.14),
                                ],
                                stops: const [0.0, 0.58, 1.0],
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(18, 16, 18, 22),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFFF6B00)
                                            .withValues(alpha: 0.92),
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: Text(
                                        '$category • ★ $rating',
                                        style: AppTextStyles.caption.copyWith(
                                          color: Colors.white,
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      name,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontFamily: AppTextStyles.fontFamily,
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                        height: 1.2,
                                      ),
                                    ),
                                    if (price.isNotEmpty) ...[
                                      const SizedBox(height: 4),
                                      Text(
                                        price,
                                        style: AppTextStyles.caption.copyWith(
                                          color: Colors.white
                                              .withValues(alpha: 0.9),
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(22),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        'Lihat Menu',
                                        style: AppTextStyles.caption.copyWith(
                                          color: Colors.black87,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 12,
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      const Icon(
                                        Icons.arrow_forward_rounded,
                                        size: 15,
                                        color: Color(0xFFFF6B00),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),
            if (items.length > 1)
              Positioned(
                bottom: -12,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.08),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: List.generate(items.length, (index) {
                      final isActive = index == _currentPage;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        width: isActive ? 16 : 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: isActive
                              ? const Color(0xFFFF6B00)
                              : Colors.grey.shade300,
                          borderRadius: BorderRadius.circular(6),
                        ),
                      );
                    }),
                  ),
                ),
              ),
          ],
        ),
        if (items.length > 1) const SizedBox(height: 14),
      ],
    );
  }
}
