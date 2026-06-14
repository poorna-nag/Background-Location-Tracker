import '../models/location_model.dart';

abstract class LocationRepository {
  Future<bool> ensurePermissions();

  Future<LocationModel> getCurrentLocation();

  Future<void> saveLocation(LocationModel location);

  Future<List<LocationModel>> getLocations();

 
  Future<void> clearLocations();
}
