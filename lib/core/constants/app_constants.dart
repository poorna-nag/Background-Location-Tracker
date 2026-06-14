/// App-wide constant values shared across features and isolates.
class AppConstants {
  AppConstants._();

  /// Platform channel used by the battery feature (Kotlin / Swift native code).
  static const String batteryChannel =
      'com.example.background_location_tracker/battery';

  /// Method name invoked over the battery platform channel.
  static const String getBatteryLevelMethod = 'getBatteryLevel';

  /// Hive box that stores recorded locations (shared by UI + background isolate).
  static const String locationsBoxName = 'locations_box';

  /// How often a location is captured while tracking (assignment requirement).
  static const Duration trackingInterval = Duration(seconds: 60);

  /// How often the home screen refreshes the battery percentage.
  static const Duration batteryRefreshInterval = Duration(seconds: 30);

  // ---- Background service event keys (UI <-> background isolate) ----

  /// Background isolate emits this with the latest saved location map.
  static const String eventLocationUpdate = 'location_update';

  /// UI asks the background isolate to stop the foreground service.
  static const String eventStopService = 'stopService';
}
