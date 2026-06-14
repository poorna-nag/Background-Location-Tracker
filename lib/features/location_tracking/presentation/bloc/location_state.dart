part of 'location_bloc.dart';

enum LocationStatus { initial, loading, ready, permissionDenied }

class LocationState extends Equatable {
  final LocationStatus status;
  final bool isTracking;
  final List<LocationModel> locations;

  const LocationState({
    this.status = LocationStatus.initial,
    this.isTracking = false,
    this.locations = const [],
  });

  LocationState copyWith({
    LocationStatus? status,
    bool? isTracking,
    List<LocationModel>? locations,
  }) {
    return LocationState(
      status: status ?? this.status,
      isTracking: isTracking ?? this.isTracking,
      locations: locations ?? this.locations,
    );
  }

  @override
  List<Object?> get props => [status, isTracking, locations];
}
