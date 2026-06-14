import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/battery_bloc.dart';

/// Displays the current battery percentage on the home screen.
/// Data comes from native code through a platform channel (see BatteryBloc).
class BatteryCard extends StatelessWidget {
  const BatteryCard({super.key});

  IconData _iconFor(int level) {
    if (level < 0) return Icons.battery_unknown;
    if (level >= 90) return Icons.battery_full;
    if (level >= 60) return Icons.battery_5_bar;
    if (level >= 30) return Icons.battery_3_bar;
    if (level >= 15) return Icons.battery_2_bar;
    return Icons.battery_alert;
  }

  Color _colorFor(int level) {
    if (level < 0) return Colors.grey;
    if (level <= 15) return Colors.red;
    if (level <= 30) return Colors.orange;
    return Colors.green;
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<BatteryBloc, BatteryState>(
      builder: (context, state) {
        final level = state.level;
        final label = level < 0 ? '--' : '$level%';
        final color = _colorFor(level);
        return Card(
          child: ListTile(
            leading: Icon(_iconFor(level), color: color, size: 32),
            title: const Text('Battery'),
            subtitle: const Text('Updated via native platform channel'),
            trailing: Text(
              label,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ),
        );
      },
    );
  }
}
