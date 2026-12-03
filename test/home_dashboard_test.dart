import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:menupedia/models/restaurant_store.dart';
import 'package:menupedia/widgets/featured_restaurant_slider.dart';

void main() {
  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('FeaturedRestaurantSlider menampilkan slide dan dapat digeser/diklik',
      (WidgetTester tester) async {
    Map<String, dynamic>? tapped;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: FeaturedRestaurantSlider(
              restaurants: RestaurantStore.restaurants,
              onTapRestaurant: (r) => tapped = r,
            ),
          ),
        ),
      ),
    );

    expect(find.text('Soto Medan Kesawan'), findsOneWidget);
    expect(find.text('Lihat Menu'), findsWidgets);

    await tester.fling(find.byType(PageView), const Offset(-500, 0), 1000);
    await tester.pumpAndSettle();

    expect(find.text('Bihun Bebek Asie Medan'), findsOneWidget);

    await tester.tap(find.text('Bihun Bebek Asie Medan'));
    await tester.pumpAndSettle();

    expect(tapped?['id'], 'resto_02');
  });
}
