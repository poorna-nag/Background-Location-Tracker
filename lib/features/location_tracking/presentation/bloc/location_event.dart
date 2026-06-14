part of 'location_bloc.dart';

abstract class LocationEvent extends Equatable {
  const LocationEvent();

  @override
  List<Object?> get props => [];
}

/// Load saved history and sync with any already-running background service.
class LocationStarted extends LocationEvent {
  const LocationStarted();
}

/// START button pressed.
class LocationTrackingStarted extends LocationEvent {
  const LocationTrackingStarted();
}

/// STOP button pressed.
class LocationTrackingStopped extends LocationEvent {
  const LocationTrackingStopped();
}

/// A new location arrived from the background isolate (internal).
class LocationReceived extends LocationEvent {
  final LocationModel location;
  const LocationReceived(this.location);

  @override
  List<Object?> get props => [location];
}

/// Delete all recorded locations.
class LocationsCleared extends LocationEvent {
  const LocationsCleared();
}
