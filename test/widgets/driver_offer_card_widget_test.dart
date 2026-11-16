import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nex_ride_app/core/constants/app_constants.dart';
import 'package:nex_ride_app/features/drivers/domain/entities/driver_entity.dart';
import 'package:nex_ride_app/features/offers/domain/entities/offer_entity.dart';
import 'package:nex_ride_app/shared/widgets/driver_offer_card.dart';

void main() {
  testWidgets('DriverOfferCard renders driver information and triggers actions', (tester) async {
    bool accepted = false;
    bool rejected = false;

    final offer = OfferEntity(
      offerId: 'offer_1',
      rideId: 'ride_1',
      driverUid: 'driver_1',
      driverName: 'Muhammad Tariq',
      driverRating: 4.9,
      vehicleDetails: const VehicleEntity(
        make: 'Honda',
        model: 'City',
        color: 'Silver',
        registrationNumber: 'ICT-1234',
        category: AppConstants.categoryStandard,
      ),
      offeredFare: 350,
      currency: 'PKR',
      status: AppConstants.offerStatusPending,
      createdAt: DateTime.now(),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: DriverOfferCard(
            offer: offer,
            onAccept: () => accepted = true,
            onReject: () => rejected = true,
          ),
        ),
      ),
    );

    expect(find.text('Muhammad Tariq'), findsOneWidget);
    expect(find.text('4.9'), findsOneWidget);
    expect(find.text('Silver Honda City (ICT-1234)'), findsOneWidget);
    expect(find.text('PKR 350'), findsOneWidget);

    // Tap Accept button
    await tester.tap(find.text('Accept Driver'));
    expect(accepted, isTrue);

    // Tap Reject button
    await tester.tap(find.byIcon(Icons.close_rounded));
    expect(rejected, isTrue);
  });
}
