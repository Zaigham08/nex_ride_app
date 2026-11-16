import 'package:get/get.dart';
import '../../features/auth/presentation/pages/forgot_password_page.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/register_page.dart';
import '../../features/auth/presentation/pages/splash_page.dart';
import '../../features/drivers/presentation/pages/driver_active_ride_page.dart';
import '../../features/drivers/presentation/pages/driver_dashboard_page.dart';
import '../../features/drivers/presentation/pages/driver_onboarding_page.dart';
import '../../features/home/presentation/pages/rider_home_page.dart';
import '../../features/locations/presentation/pages/location_search_page.dart';
import '../../features/profile/presentation/pages/profile_page.dart';
import '../../features/rides/presentation/pages/active_ride_page.dart';
import '../../features/rides/presentation/pages/ride_details_page.dart';
import '../../features/rides/presentation/pages/ride_history_page.dart';
import '../../features/rides/presentation/pages/ride_negotiation_page.dart';
import '../app_binding.dart';
import 'app_routes.dart';

class AppPages {
  static const initial = AppRoutes.splash;

  static final routes = [
    GetPage(
      name: AppRoutes.splash,
      page: () => const SplashPage(),
    ),
    GetPage(
      name: AppRoutes.login,
      page: () => const LoginPage(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: AppRoutes.register,
      page: () => const RegisterPage(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.forgotPassword,
      page: () => const ForgotPasswordPage(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.driverOnboarding,
      page: () => const DriverOnboardingPage(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.riderHome,
      page: () => const RiderHomePage(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: AppRoutes.locationSearch,
      page: () => const LocationSearchPage(),
      binding: LocationSearchBinding(),
      transition: Transition.downToUp,
    ),
    GetPage(
      name: AppRoutes.rideNegotiation,
      page: () => const RideNegotiationPage(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.activeRide,
      page: () => const ActiveRidePage(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: AppRoutes.driverDashboard,
      page: () => const DriverDashboardPage(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: AppRoutes.driverActiveRide,
      page: () => const DriverActiveRidePage(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: AppRoutes.rideHistory,
      page: () => const RideHistoryPage(),
      binding: RideHistoryBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.rideDetails,
      page: () => const RideDetailsPage(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.profile,
      page: () => const ProfilePage(),
      transition: Transition.rightToLeft,
    ),
  ];
}
