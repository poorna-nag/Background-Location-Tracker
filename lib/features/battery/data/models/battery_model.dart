import 'package:equatable/equatable.dart';

/// Simple model wrapping the device battery percentage (0-100).
class BatteryModel extends Equatable {
  final int level;

  const BatteryModel({required this.level});

  @override
  List<Object?> get props => [level];
}
