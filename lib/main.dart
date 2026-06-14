import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'core/constants/app_constants.dart';
import 'core/services/background_location_service.dart';
import 'features/battery/data/repositories/battery_repository.dart';
import 'features/battery/data/repositories/battery_repository_impl.dart';
import 'features/battery/presentation/bloc/battery_bloc.dart';
import 'features/location_tracking/data/repositories/location_repository.dart';
import 'features/location_tracking/data/repositories/location_repository_impl.dart';
import 'features/location_tracking/presentation/bloc/location_bloc.dart';
import 'features/location_tracking/presentation/screen/home_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Local storage (shared with the background isolate).
  await Hive.initFlutter();
  final box = await Hive.openBox(AppConstants.locationsBoxName);

  // Background tracking service.
  final backgroundService = BackgroundLocationService();
  await backgroundService.initialize();

  // Repositories (data layer).
  final LocationRepository locationRepository = LocationRepositoryImpl(box);
  final BatteryRepository batteryRepository = BatteryRepositoryImpl();

  runApp(MyApp(
    locationRepository: locationRepository,
    batteryRepository: batteryRepository,
    backgroundService: backgroundService,
  ));
}

class MyApp extends StatelessWidget {
  final LocationRepository locationRepository;
  final BatteryRepository batteryRepository;
  final BackgroundLocationService backgroundService;

  const MyApp({
    super.key,
    required this.locationRepository,
    required this.batteryRepository,
    required this.backgroundService,
  });

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => LocationBloc(
            repository: locationRepository,
            service: backgroundService,
          )..add(const LocationStarted()),
        ),
        BlocProvider(
          create: (_) =>
              BatteryBloc(batteryRepository)..add(const BatteryStarted()),
        ),
      ],
      child: MaterialApp(
        title: 'Background Location Tracker',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorSchemeSeed: Colors.indigo,
          useMaterial3: true,
        ),
        home: const HomeScreen(),
      ),
    );
  }
}
