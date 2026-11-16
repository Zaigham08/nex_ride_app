import 'package:flutter_test/flutter_test.dart';
import 'package:nex_ride_app/core/constants/app_constants.dart';
import 'package:nex_ride_app/features/drivers/data/models/driver_model.dart';
import 'package:nex_ride_app/features/offers/data/datasources/offer_remote_data_source.dart';
import 'package:nex_ride_app/features/offers/data/models/offer_model.dart';
import 'package:nex_ride_app/features/offers/data/repositories/offer_repository_impl.dart';

class FakeOfferRemoteDataSource implements OfferRemoteDataSource {
  String _lastStatus = AppConstants.offerStatusPending;

  OfferModel _makeModel({String? status, int fare = 350}) => OfferModel(
        offerId: 'o1',
        rideId: 'r1',
        driverUid: 'd1',
        driverName: 'Ali Driver',
        driverRating: 4.7,
        vehicleDetails: const VehicleModel(
          make: 'Toyota',
          model: 'Corolla',
          color: 'White',
          registrationNumber: 'LEA-123',
          category: 'STANDARD',
        ),
        offeredFare: fare,
        currency: 'PKR',
        status: status ?? _lastStatus,
        createdAt: DateTime.now(),
      );

  @override
  Future<OfferModel> submitOffer({required String rideId, required int offeredFare}) async {
    _lastStatus = AppConstants.offerStatusPending;
    return _makeModel(fare: offeredFare);
  }

  @override
  Future<List<OfferModel>> getOffers(String rideId) async => [_makeModel()];

  @override
  Future<OfferModel> acceptOffer({required String rideId, required String offerId}) async {
    _lastStatus = AppConstants.offerStatusAccepted;
    return _makeModel(status: AppConstants.offerStatusAccepted);
  }

  @override
  Future<OfferModel> rejectOffer({required String rideId, required String offerId}) async {
    _lastStatus = AppConstants.offerStatusRejected;
    return _makeModel(status: AppConstants.offerStatusRejected);
  }

  @override
  Future<OfferModel> withdrawOffer({required String rideId, required String offerId}) async {
    _lastStatus = AppConstants.offerStatusWithdrawn;
    return _makeModel(status: AppConstants.offerStatusWithdrawn);
  }
}

void main() {
  group('OfferRepositoryImpl tests', () {
    late FakeOfferRemoteDataSource fakeDs;
    late OfferRepositoryImpl repo;

    setUp(() {
      fakeDs = FakeOfferRemoteDataSource();
      repo = OfferRepositoryImpl(fakeDs);
    });

    test('submitOffer returns PENDING offer with correct fare', () async {
      final offer = await repo.submitOffer(rideId: 'r1', offeredFare: 380);
      expect(offer.offeredFare, 380);
      expect(offer.status, AppConstants.offerStatusPending);
      expect(offer.isPending, isTrue);
    });

    test('getOffers returns list of offers', () async {
      final offers = await repo.getOffers('r1');
      expect(offers, isNotEmpty);
      expect(offers.first.rideId, 'r1');
    });

    test('acceptOffer returns ACCEPTED status', () async {
      final offer = await repo.acceptOffer(rideId: 'r1', offerId: 'o1');
      expect(offer.status, AppConstants.offerStatusAccepted);
      expect(offer.isAccepted, isTrue);
    });

    test('rejectOffer returns REJECTED status', () async {
      final offer = await repo.rejectOffer(rideId: 'r1', offerId: 'o1');
      expect(offer.status, AppConstants.offerStatusRejected);
      expect(offer.isRejected, isTrue);
    });

    test('withdrawOffer returns WITHDRAWN status', () async {
      final offer = await repo.withdrawOffer(rideId: 'r1', offerId: 'o1');
      expect(offer.status, AppConstants.offerStatusWithdrawn);
      expect(offer.isWithdrawn, isTrue);
    });

    test('OfferModel.fromJson parses JSON correctly', () {
      final json = {
        'offer_id': 'o99',
        'ride_id': 'r99',
        'driver_uid': 'd99',
        'driver_name': 'Bob',
        'driver_rating': 4.2,
        'vehicle_details': {
          'make': 'Suzuki',
          'model': 'Alto',
          'color': 'Red',
          'registration_number': 'ISL-001',
          'category': 'ECONOMY',
        },
        'offered_fare': 250,
        'currency': 'PKR',
        'status': 'PENDING',
        'created_at': DateTime.now().toIso8601String(),
      };

      final model = OfferModel.fromJson(json);
      final entity = model.toEntity();

      expect(entity.offerId, 'o99');
      expect(entity.driverName, 'Bob');
      expect(entity.offeredFare, 250);
      expect(entity.vehicleDetails.make, 'Suzuki');
      expect(entity.isPending, isTrue);
    });
  });
}
