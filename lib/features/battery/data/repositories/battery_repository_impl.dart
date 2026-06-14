import 'package:flutter/services.dart';

import '../../../../core/constants/app_constants.dart';
import '../models/battery_model.dart';
import 'battery_repository.dart';

class BatteryRepositoryImpl implements BatteryRepository {
  static const MethodChannel _channel = MethodChannel(AppConstants.batteryChannel);

  @override
  Future<BatteryModel> getBatteryLevel() async {
    final int level =
        await _channel.invokeMethod<int>(AppConstants.getBatteryLevelMethod) ??
            -1;
    return BatteryModel(level: level);
  }
}
