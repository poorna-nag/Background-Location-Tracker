import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../../core/services/background_location_service.dart';
import '../../data/models/location_model.dart';
import '../../data/repositories/location_repository.dart';

part 'location_event.dart';
part 'location_state.dart';

class LocationBloc extends Bloc<LocationEvent, LocationState> {
  final LocationRepository repository;
  final BackgroundLocationService service;
  StreamSubscription<Map<String, dynamic>?>? _updatesSub;

  LocationBloc({required this.repository, required this.service})
      : super(const LocationState()) {
    on<LocationStarted>(_onStarted);
    on<LocationTrackingStarted>(_onTrackingStarted);
    on<LocationTrackingStopped>(_onTrackingStopped);
    on<LocationReceived>(_onReceived);
    on<LocationsCleared>(_onCleared);
  }

  Future<void> _onStarted(
    LocationStarted event,
    Emitter<LocationState> emit,
  ) async {
    emit(state.copyWith(status: LocationStatus.loading));
    final saved = await repository.getLocations();
    final running = await service.isRunning();
    _listenForUpdates();
    emit(state.copyWith(
      status: LocationStatus.ready,
      locations: saved,
      isTracking: running,
    ));
  }

  Future<void> _onTrackingStarted(
    LocationTrackingStarted event,
    Emitter<LocationState> emit,
  ) async {
    final granted = await repository.ensurePermissions();
    if (!granted) {
      emit(state.copyWith(status: LocationStatus.permissionDenied));
      return;
    }
    // Best-effort: "all the time" location + notification (Android 13+).
    await Permission.locationAlways.request();
    await Permission.notification.request();

    await service.start();
    _listenForUpdates();
    emit(state.copyWith(status: LocationStatus.ready, isTracking: true));
  }

  Future<void> _onTrackingStopped(
    LocationTrackingStopped event,
    Emitter<LocationState> emit,
  ) async {
    service.stop();
    emit(state.copyWith(isTracking: false));
  }

  void _onReceived(LocationReceived event, Emitter<LocationState> emit) {
    emit(state.copyWith(locations: [...state.locations, event.location]));
  }

  Future<void> _onCleared(
    LocationsCleared event,
    Emitter<LocationState> emit,
  ) async {
    await repository.clearLocations();
    emit(state.copyWith(locations: const []));
  }

  void _listenForUpdates() {
    _updatesSub ??= service.onLocationUpdate.listen((data) {
      if (data == null) return;
      add(LocationReceived(LocationModel.fromMap(data)));
    });
  }

  @override
  Future<void> close() {
    _updatesSub?.cancel();
    return super.close();
  }
}
