import 'package:flutter/material.dart';

import '../models/session_models.dart';
import '../providers/gps_provider.dart';

class GpsPanel extends StatelessWidget {
  final SessionStatus status;
  final GpsProvider gps;
  final VoidCallback onPushGps;
  final void Function(bool) onSetAutoPush;
  final void Function(int) onSetAutoPushHz;

  const GpsPanel({
    super.key,
    required this.status,
    required this.gps,
    required this.onPushGps,
    required this.onSetAutoPush,
    required this.onSetAutoPushHz,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.location_on, size: 16),
            const SizedBox(width: 4),
            Text(gps.coordinateText),
            const Spacer(),
            const Icon(Icons.circle, size: 8, color: Colors.green),
            const SizedBox(width: 4),
            Text(gps.hasSignal ? '有信号' : '无信号'),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            const Text('自动推送'),
            const Spacer(),
            Switch(
              value: status.gpsAutoPushEnabled,
              onChanged: onSetAutoPush,
            ),
          ],
        ),
        Row(
          children: [
            Text('推送频率: ${status.gpsAutoPushHz} Hz'),
            const Spacer(),
            DropdownButton<int>(
              value: status.gpsAutoPushHz.clamp(1, 10),
              items: [1, 2, 5, 10].map((hz) {
                return DropdownMenuItem(value: hz, child: Text('$hz Hz'));
              }).toList(),
              onChanged: (v) {
                if (v != null) onSetAutoPushHz(v);
              },
            ),
          ],
        ),
        const SizedBox(height: 8),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: gps.hasSignal && status.protocolReady ? onPushGps : null,
            icon: const Icon(Icons.send),
            label: const Text('手动推送 GPS'),
          ),
        ),
        if (status.lastGpsCoordinate != null) ...[
          const SizedBox(height: 4),
          Text(
            '上次: ${status.lastGpsCoordinate}',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ],
    );
  }
}
