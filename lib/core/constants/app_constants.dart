class AppConstants {
  // Vehicle Categories
  static const String categoryBike = 'BIKE';
  static const String categoryRickshaw = 'RICKSHAW';
  static const String categoryStandard = 'STANDARD';
  static const String categoryComfort = 'COMFORT';
  static const String categoryAc = 'AC';

  static const List<String> allVehicleCategories = [
    categoryBike,
    categoryRickshaw,
    categoryStandard,
    categoryComfort,
    categoryAc,
  ];

  // User Roles
  static const String roleRider = 'RIDER';
  static const String roleDriver = 'DRIVER';
  static const String roleBoth = 'BOTH';

  static const List<String> allUserRoles = [
    roleRider,
    roleDriver,
    roleBoth,
  ];

  // Ride Statuses
  static const String statusSearching = 'SEARCHING';
  static const String statusDriverSelected = 'DRIVER_SELECTED';
  static const String statusDriverArriving = 'DRIVER_ARRIVING';
  static const String statusDriverArrived = 'DRIVER_ARRIVED';
  static const String statusInProgress = 'IN_PROGRESS';
  static const String statusCompleted = 'COMPLETED';
  static const String statusCancelled = 'CANCELLED';
  static const String statusExpired = 'EXPIRED';

  // Offer Statuses
  static const String offerStatusPending = 'PENDING';
  static const String offerStatusAccepted = 'ACCEPTED';
  static const String offerStatusRejected = 'REJECTED';
  static const String offerStatusWithdrawn = 'WITHDRAWN';

  // Driver Availability Statuses
  static const String driverStatusAvailable = 'AVAILABLE';
  static const String driverStatusBusy = 'BUSY';
  static const String driverStatusOffline = 'OFFLINE';

  // Default coordinate (Lahore, Pakistan center)
  static const double defaultLat = 31.5204;
  static const double defaultLon = 74.3587;
}
