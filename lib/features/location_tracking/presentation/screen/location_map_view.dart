import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../data/models/location_model.dart';

/// Shows the recorded locations on an OpenStreetMap map: a marker per fix,
/// a polyline connecting them in order, and an emphasized last position.
class LocationMapView extends StatelessWidget {
  final List<LocationModel> locations;
  const LocationMapView({super.key, required this.locations});

  @override
  Widget build(BuildContext context) {
    if (locations.isEmpty) {
      return const Center(
        child: Text('No locations yet. Press START to begin tracking.'),
      );
    }

    final points = locations
        .map((l) => LatLng(l.latitude, l.longitude))
        .toList(growable: false);
    final last = points.last;

    return FlutterMap(
      options: MapOptions(
        initialCenter: last,
        initialZoom: 16,
      ),
      children: [
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'com.example.background_location_tracker',
        ),
        if (points.length > 1)
          PolylineLayer(
            polylines: [
              Polyline(
                points: points,
                strokeWidth: 4,
                color: Colors.indigo,
              ),
            ],
          ),
        MarkerLayer(
          markers: [
            for (var i = 0; i < points.length; i++)
              Marker(
                point: points[i],
                width: 36,
                height: 36,
                child: Icon(
                  i == points.length - 1
                      ? Icons.my_location
                      : Icons.circle,
                  color: i == points.length - 1
                      ? Colors.red
                      : Colors.indigo,
                  size: i == points.length - 1 ? 32 : 14,
                ),
              ),
          ],
        ),
        const RichAttributionWidget(
          attributions: [
            TextSourceAttribution('© OpenStreetMap contributors'),
          ],
        ),
      ],
    );
  }
}
