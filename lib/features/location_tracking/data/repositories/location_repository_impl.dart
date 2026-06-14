import 'package:geolocator/geolocator.dart';
import 'package:hive/hive.dart';

import '../models/location_model.dart';
import 'location_repository.dart';

class LocationRepositoryImpl implements LocationRepository {
  final Box _box;

  LocationRepositoryImpl(this._box);

  @override
  Future<bool> ensurePermissions() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return false;

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    return permission == LocationPermission.always ||
        permission == LocationPermission.whileInUse;
  }

  @override
  Future<LocationModel> getCurrentLocation() async {
    final position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
      ),
    );
    return LocationModel(
      latitude: position.latitude,
      longitude: position.longitude,
      accuracy: position.accuracy,
      timestamp: position.timestamp,
    );
  }

  @override
  Future<void> saveLocation(LocationModel location) async {
    await _box.add(location.toMap());
  }

  @override
  Future<List<LocationModel>> getLocations() async {
    return _box.values
        .whereType<Map>()
        .map((e) => LocationModel.fromMap(e))
        .toList();
  }

  @override
  Future<void> clearLocations() async {
    await _box.clear();
  }
}
