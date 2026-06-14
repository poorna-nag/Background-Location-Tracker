part of 'battery_bloc.dart';

enum BatteryStatus { initial, loaded, error }

class BatteryState extends Equatable {
  final BatteryStatus status;
  final int level;

  const BatteryState({
    this.status = BatteryStatus.initial,
    this.level = -1,
  });

  BatteryState copyWith({BatteryStatus? status, int? level}) {
    return BatteryState(
      status: status ?? this.status,
      level: level ?? this.level,
    );
  }

  @override
  List<Object?> get props => [status, level];
}
