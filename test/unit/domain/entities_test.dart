import 'package:flutter_test/flutter_test.dart';
import 'package:nex_ride_app/core/constants/app_constants.dart';
import 'package:nex_ride_app/features/drivers/domain/entities/driver_entity.dart';
import 'package:nex_ride_app/features/offers/domain/entities/offer_entity.dart';
import 'package:nex_ride_app/features/rides/domain/entities/ride_entity.dart';

void main() {
  group('RideEntity — domain logic', () {
    RideEntity makeRide(String status) => RideEntity(
          rideId: 'r1',
          quoteId: 'q1',
          riderUid: 'u1',
          pickup: const RideLocation(address: 'A', latitude: 31.5, longitude: 74.3),
          destination: const RideLocation(address: 'B', latitude: 31.4, longitude: 74.2),
          vehicleCategory: 'STANDARD',
          distanceMeters: 5000,
          durationSeconds: 900,
          currency: 'PKR',
          recommendedFare: 300,
          minimumAllowedFare: 270,
          maximumAllowedFare: 450,
          riderProposedFare: 290,
          status: status,
          createdAt: DateTime.now(),
        );

    test('isActive is true for SEARCHING', () {
      expect(makeRide(AppConstants.statusSearching).isActive, isTrue);
    });

    test('isActive is true for DRIVER_SELECTED', () {
      expect(makeRide(AppConstants.statusDriverSelected).isActive, isTrue);
    });

    test('isActive is true for DRIVER_ARRIVING', () {
      expect(makeRide(AppConstants.statusDriverArriving).isActive, isTrue);
    });

    test('isActive is true for DRIVER_ARRIVED', () {
      expect(makeRide(AppConstants.statusDriverArrived).isActive, isTrue);
    });

    test('isActive is true for IN_PROGRESS', () {
      expect(makeRide(AppConstants.statusInProgress).isActive, isTrue);
    });

    test('isActive is false for COMPLETED', () {
      expect(makeRide(AppConstants.statusCompleted).isActive, isFalse);
    });

    test('isActive is false for CANCELLED', () {
      expect(makeRide(AppConstants.statusCancelled).isActive, isFalse);
    });

    test('isActive is false for EXPIRED', () {
      expect(makeRide(AppConstants.statusExpired).isActive, isFalse);
    });

    test('RideLocation exposes correct LatLng', () {
      const loc = RideLocation(address: 'Test', latitude: 33.72, longitude: 73.04);
      expect(loc.latLng.latitude, 33.72);
      expect(loc.latLng.longitude, 73.04);
    });
  });

  group('OfferEntity — domain logic', () {
    OfferEntity makeOffer(String status) => OfferEntity(
          offerId: 'o1',
          rideId: 'r1',
          driverUid: 'd1',
          driverName: 'Ali',
          driverRating: 4.5,
          vehicleDetails: const VehicleEntity(
            make: 'Honda',
            model: 'Civic',
            color: 'Black',
            registrationNumber: 'ICT-999',
            category: 'STANDARD',
          ),
          offeredFare: 350,
          currency: 'PKR',
          status: status,
          createdAt: DateTime.now(),
        );

    test('isPending returns true for PENDING', () {
      expect(makeOffer('PENDING').isPending, isTrue);
    });

    test('isAccepted returns true for ACCEPTED', () {
      expect(makeOffer('ACCEPTED').isAccepted, isTrue);
    });

    test('isRejected returns true for REJECTED', () {
      expect(makeOffer('REJECTED').isRejected, isTrue);
    });

    test('isWithdrawn returns true for WITHDRAWN', () {
      expect(makeOffer('WITHDRAWN').isWithdrawn, isTrue);
    });
  });

  group('DriverEntity — domain logic', () {
    test('VehicleEntity stores all fields', () {
      const v = VehicleEntity(
        make: 'Toyota',
        model: 'Corolla',
        color: 'White',
        registrationNumber: 'LEA-1234',
        category: 'STANDARD',
      );
      expect(v.make, 'Toyota');
      expect(v.category, 'STANDARD');
    });

    test('DriverEntity exposes vehicle details', () {
      const d = DriverEntity(
        uid: 'd1',
        vehicle: VehicleEntity(
          make: 'Suzuki',
          model: 'Alto',
          color: 'Red',
          registrationNumber: 'RWP-456',
          category: 'ECONOMY',
        ),
        verificationStatus: 'VERIFIED',
        availabilityStatus: 'AVAILABLE',
        rating: 4.9,
        totalRides: 100,
      );
      expect(d.vehicle.make, 'Suzuki');
      expect(d.rating, 4.9);
      expect(d.totalRides, 100);
    });
  });
}
