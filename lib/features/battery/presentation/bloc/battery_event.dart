part of 'battery_bloc.dart';

abstract class BatteryEvent extends Equatable {
  const BatteryEvent();

  @override
  List<Object?> get props => [];
}

/// Start watching the battery (kicks off periodic refresh).
class BatteryStarted extends BatteryEvent {
  const BatteryStarted();
}

/// Read the current battery level once.
class BatteryRefreshed extends BatteryEvent {
  const BatteryRefreshed();
}
