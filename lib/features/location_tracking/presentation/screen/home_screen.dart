import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../battery/presentation/screen/battery_card.dart';
import '../../data/models/location_model.dart';
import '../bloc/location_bloc.dart';
import 'location_map_view.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Background Location Tracker'),
          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.list), text: 'List'),
              Tab(icon: Icon(Icons.map), text: 'Map'),
            ],
          ),
          actions: [
            BlocBuilder<LocationBloc, LocationState>(
              buildWhen: (a, b) => a.locations != b.locations,
              builder: (context, state) {
                if (state.locations.isEmpty) return const SizedBox.shrink();
                return IconButton(
                  tooltip: 'Clear history',
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => context
                      .read<LocationBloc>()
                      .add(const LocationsCleared()),
                );
              },
            ),
          ],
        ),
        body: BlocConsumer<LocationBloc, LocationState>(
          listenWhen: (a, b) => a.status != b.status,
          listener: (context, state) {
            if (state.status == LocationStatus.permissionDenied) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    'Location permission / service is required to track.',
                  ),
                ),
              );
            }
          },
          builder: (context, state) {
            if (state.status == LocationStatus.loading ||
                state.status == LocationStatus.initial) {
              return const Center(child: CircularProgressIndicator());
            }
            return Column(
              children: [
                const Padding(
                  padding: EdgeInsets.all(12),
                  child: BatteryCard(),
                ),
                _TrackingControls(isTracking: state.isTracking),
                _RecordCountBar(count: state.locations.length),
                const Divider(height: 1),
                Expanded(
                  child: TabBarView(
                    children: [
                      _LocationList(locations: state.locations),
                      LocationMapView(locations: state.locations),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _TrackingControls extends StatelessWidget {
  final bool isTracking;
  const _TrackingControls({required this.isTracking});

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<LocationBloc>();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: [
          Expanded(
            child: ElevatedButton.icon(
              onPressed: isTracking
                  ? null
                  : () => bloc.add(const LocationTrackingStarted()),
              icon: const Icon(Icons.play_arrow),
              label: const Text('START'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: ElevatedButton.icon(
              onPressed: isTracking
                  ? () => bloc.add(const LocationTrackingStopped())
                  : null,
              icon: const Icon(Icons.stop),
              label: const Text('STOP'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RecordCountBar extends StatelessWidget {
  final int count;
  const _RecordCountBar({required this.count});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          'Recorded locations: $count  •  every 60s',
          style: Theme.of(context).textTheme.titleSmall,
        ),
      ),
    );
  }
}

class _LocationList extends StatelessWidget {
  final List<LocationModel> locations;
  const _LocationList({required this.locations});

  String _formatTime(DateTime t) {
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(t.hour)}:${two(t.minute)}:${two(t.second)}  '
        '${two(t.day)}/${two(t.month)}/${t.year}';
  }

  @override
  Widget build(BuildContext context) {
    if (locations.isEmpty) {
      return const Center(
        child: Text('No locations yet. Press START to begin tracking.'),
      );
    }
    // Newest first.
    final items = locations.reversed.toList();
    return ListView.separated(
      itemCount: items.length,
      separatorBuilder: (_, _) => const Divider(height: 1),
      itemBuilder: (context, index) {
        final loc = items[index];
        return ListTile(
          leading: CircleAvatar(child: Text('${items.length - index}')),
          title: Text(
            'Lat: ${loc.latitude.toStringAsFixed(6)}, '
            'Lng: ${loc.longitude.toStringAsFixed(6)}',
          ),
          subtitle: Text(
            '${_formatTime(loc.timestamp)}  •  ±${loc.accuracy.toStringAsFixed(0)}m',
          ),
        );
      },
    );
  }
}
