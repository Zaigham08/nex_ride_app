import 'package:get/get.dart';

import '../core/firebase/firebase_auth_service.dart';
import '../core/location/location_service.dart';
import '../core/network/dio_client.dart';
import '../core/websocket/websocket_manager.dart';
import '../features/auth/data/datasources/auth_remote_data_source.dart';
import '../features/auth/data/repositories/auth_repository_impl.dart';
import '../features/auth/data/repositories/user_repository_impl.dart';
import '../features/auth/domain/repositories/auth_repository.dart';
import '../features/auth/presentation/controllers/auth_controller.dart';
import '../features/drivers/data/datasources/driver_remote_data_source.dart';
import '../features/drivers/data/repositories/driver_repository_impl.dart';
import '../features/drivers/domain/repositories/driver_repository.dart';
import '../features/drivers/presentation/controllers/driver_controller.dart';
import '../features/locations/data/datasources/location_remote_data_source.dart';
import '../features/locations/data/repositories/location_repository_impl.dart';
import '../features/locations/domain/repositories/location_repository.dart';
import '../features/locations/presentation/controllers/location_search_controller.dart';
import '../features/offers/data/datasources/offer_remote_data_source.dart';
import '../features/offers/data/repositories/offer_repository_impl.dart';
import '../features/offers/domain/repositories/offer_repository.dart';
import '../features/pricing/data/datasources/pricing_remote_data_source.dart';
import '../features/pricing/data/repositories/pricing_repository_impl.dart';
import '../features/pricing/domain/repositories/pricing_repository.dart';
import '../features/rides/data/datasources/ride_remote_data_source.dart';
import '../features/rides/data/repositories/ride_repository_impl.dart';
import '../features/rides/domain/repositories/ride_repository.dart';
import '../features/rides/presentation/controllers/ride_history_controller.dart';
import '../features/rides/presentation/controllers/rider_ride_controller.dart';

class AppBinding extends Bindings {
  @override
  void dependencies() {
    // Core Services
    Get.lazyPut<FirebaseAuthService>(
      () => FirebaseAuthServiceImpl(),
      fenix: true,
    );

    Get.lazyPut<DioClient>(
      () => DioClient(authService: Get.find<FirebaseAuthService>()),
      fenix: true,
    );

    Get.lazyPut<LocationService>(() => LocationServiceImpl(), fenix: true);

    Get.lazyPut<WebSocketManager>(
      () => WebSocketManagerImpl(authService: Get.find<FirebaseAuthService>()),
      fenix: true,
    );

    // Data Sources
    Get.lazyPut<AuthRemoteDataSource>(
      () => AuthRemoteDataSourceImpl(Get.find<DioClient>()),
      fenix: true,
    );

    Get.lazyPut<LocationRemoteDataSource>(
      () => LocationRemoteDataSourceImpl(Get.find<DioClient>()),
      fenix: true,
    );

    Get.lazyPut<PricingRemoteDataSource>(
      () => PricingRemoteDataSourceImpl(Get.find<DioClient>()),
      fenix: true,
    );

    Get.lazyPut<DriverRemoteDataSource>(
      () => DriverRemoteDataSourceImpl(Get.find<DioClient>()),
      fenix: true,
    );

    Get.lazyPut<RideRemoteDataSource>(
      () => RideRemoteDataSourceImpl(Get.find<DioClient>()),
      fenix: true,
    );

    Get.lazyPut<OfferRemoteDataSource>(
      () => OfferRemoteDataSourceImpl(Get.find<DioClient>()),
      fenix: true,
    );

    // Repositories
    Get.lazyPut<AuthRepository>(
      () => AuthRepositoryImpl(
        Get.find<AuthRemoteDataSource>(),
        Get.find<FirebaseAuthService>(),
      ),
      fenix: true,
    );

    Get.lazyPut<UserRepository>(
      () => UserRepositoryImpl(Get.find<AuthRemoteDataSource>()),
      fenix: true,
    );

    Get.lazyPut<LocationRepository>(
      () => LocationRepositoryImpl(Get.find<LocationRemoteDataSource>()),
      fenix: true,
    );

    Get.lazyPut<PricingRepository>(
      () => PricingRepositoryImpl(Get.find<PricingRemoteDataSource>()),
      fenix: true,
    );

    Get.lazyPut<DriverRepository>(
      () => DriverRepositoryImpl(Get.find<DriverRemoteDataSource>()),
      fenix: true,
    );

    Get.lazyPut<RideRepository>(
      () => RideRepositoryImpl(Get.find<RideRemoteDataSource>()),
      fenix: true,
    );

    Get.lazyPut<OfferRepository>(
      () => OfferRepositoryImpl(Get.find<OfferRemoteDataSource>()),
      fenix: true,
    );

    // Controllers
    Get.put<AuthController>(
      AuthController(
        authRepository: Get.find<AuthRepository>(),
        userRepository: Get.find<UserRepository>(),
        driverRepository: Get.find<DriverRepository>(),
        webSocketManager: Get.find<WebSocketManager>(),
      ),
      permanent: true,
    );

    Get.lazyPut<RiderRideController>(
      () => RiderRideController(
        locationRepository: Get.find<LocationRepository>(),
        pricingRepository: Get.find<PricingRepository>(),
        rideRepository: Get.find<RideRepository>(),
        offerRepository: Get.find<OfferRepository>(),
        locationService: Get.find<LocationService>(),
        webSocketManager: Get.find<WebSocketManager>(),
      ),
      fenix: true,
    );

    Get.lazyPut<DriverController>(
      () => DriverController(
        driverRepository: Get.find<DriverRepository>(),
        rideRepository: Get.find<RideRepository>(),
        offerRepository: Get.find<OfferRepository>(),
        locationService: Get.find<LocationService>(),
        webSocketManager: Get.find<WebSocketManager>(),
      ),
      fenix: true,
    );
  }
}

class LocationSearchBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<LocationSearchController>(
      () => LocationSearchController(
        locationRepository: Get.find<LocationRepository>(),
      ),
    );
  }
}

class RideHistoryBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<RideHistoryController>(
      () => RideHistoryController(rideRepository: Get.find<RideRepository>()),
    );
  }
}
