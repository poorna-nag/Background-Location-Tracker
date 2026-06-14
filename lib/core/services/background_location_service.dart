import 'dart:async';
import 'dart:ui';

import 'package:flutter/widgets.dart';
import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../features/location_tracking/data/repositories/location_repository_impl.dart';
import '../constants/app_constants.dart';

/// Wraps [FlutterBackgroundService] so the rest of the app talks to a small,
/// feature-agnostic API. On Android this runs as a foreground service, which
/// keeps tracking alive while backgrounded, minimized, screen-locked, and
/// (via START_STICKY) restarts after the app is force-killed.
class BackgroundLocationService {
  final FlutterBackgroundService _service = FlutterBackgroundService();

  /// Must be called once at startup (before start/stop).
  Future<void> initialize() async {
    await _service.configure(
      androidConfiguration: AndroidConfiguration(
        onStart: onStart,
        autoStart: false,
        isForegroundMode: true,
        autoStartOnBoot: false,
        initialNotificationTitle: 'Location Tracker',
        initialNotificationContent: 'Preparing to track…',
        foregroundServiceTypes: [AndroidForegroundType.location],
      ),
      iosConfiguration: IosConfiguration(
        onForeground: onStart,
        onBackground: onIosBackground,
        autoStart: false,
      ),
    );
  }

  Future<bool> isRunning() => _service.isRunning();

  Future<void> start() async {
    if (await _service.isRunning()) return;
    await _service.startService();
  }

  void stop() => _service.invoke(AppConstants.eventStopService);

  /// Emits each newly recorded location (already persisted to Hive).
  Stream<Map<String, dynamic>?> get onLocationUpdate =>
      _service.on(AppConstants.eventLocationUpdate);
}

/// Background isolate entry point. Captures + persists a location every 60s.
@pragma('vm:entry-point')
void onStart(ServiceInstance service) async {
  DartPluginRegistrant.ensureInitialized();

  // Hive lives in its own isolate here; open the shared box for writing.
  await Hive.initFlutter();
  final box = await Hive.openBox(AppConstants.locationsBoxName);
  final repository = LocationRepositoryImpl(box);

  service.on(AppConstants.eventStopService).listen((event) async {
    await service.stopSelf();
  });

  Future<void> capture() async {
    try {
      if (!await repository.ensurePermissions()) return;
      final location = await repository.getCurrentLocation();
      await repository.saveLocation(location);
      service.invoke(AppConstants.eventLocationUpdate, location.toMap());

      if (service is AndroidServiceInstance) {
        await service.setForegroundNotificationInfo(
          title: 'Tracking location',
          content:
              '${location.latitude.toStringAsFixed(4)}, ${location.longitude.toStringAsFixed(4)}'
              '  (±${location.accuracy.toStringAsFixed(0)}m)',
        );
      }
    } catch (_) {
      // Ignore a single failed sample; the next tick will try again.
    }
  }

  await capture(); // capture immediately on start …
  Timer.periodic(AppConstants.trackingInterval, (_) => capture()); // … then every 60s.
}

/// Required by the plugin for iOS background fetch.
@pragma('vm:entry-point')
Future<bool> onIosBackground(ServiceInstance service) async {
  WidgetsFlutterBinding.ensureInitialized();
  DartPluginRegistrant.ensureInitialized();
  return true;
}
