import '../models/battery_model.dart';

/// Contract for reading the device battery status.
abstract class BatteryRepository {
  /// Returns the current battery percentage via the native platform channel.
  Future<BatteryModel> getBatteryLevel();
}
