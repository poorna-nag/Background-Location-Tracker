import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_constants.dart';
import '../../data/repositories/battery_repository.dart';

part 'battery_event.dart';
part 'battery_state.dart';

class BatteryBloc extends Bloc<BatteryEvent, BatteryState> {
  final BatteryRepository repository;
  Timer? _timer;

  BatteryBloc(this.repository) : super(const BatteryState()) {
    on<BatteryStarted>(_onStarted);
    on<BatteryRefreshed>(_onRefreshed);
  }

  Future<void> _onStarted(
    BatteryStarted event,
    Emitter<BatteryState> emit,
  ) async {
    // Refresh immediately, then on a fixed interval.
    add(const BatteryRefreshed());
    _timer?.cancel();
    _timer = Timer.periodic(
      AppConstants.batteryRefreshInterval,
      (_) => add(const BatteryRefreshed()),
    );
  }

  Future<void> _onRefreshed(
    BatteryRefreshed event,
    Emitter<BatteryState> emit,
  ) async {
    try {
      final battery = await repository.getBatteryLevel();
      emit(state.copyWith(status: BatteryStatus.loaded, level: battery.level));
    } catch (_) {
      emit(state.copyWith(status: BatteryStatus.error));
    }
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
