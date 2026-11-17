import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nex_ride_app/core/constants/app_constants.dart';
import 'package:nex_ride_app/shared/widgets/vehicle_category_card.dart';

void main() {
  testWidgets('fits text and fare in a narrow card', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 120,
            height: 90,
            child: VehicleCategoryCard(
              category: AppConstants.categoryRickshaw,
              isSelected: false,
              fareText: 'PKR 1,234,567',
              onTap: () {},
            ),
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
  });
}
