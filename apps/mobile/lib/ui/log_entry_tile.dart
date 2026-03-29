import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/session_models.dart';

class LogEntryTile extends StatelessWidget {
  final SessionLogEntry entry;

  const LogEntryTile({super.key, required this.entry});

  @override
  Widget build(BuildContext context) {
    final color = _colorFor(entry.category, context);
    final label = entry.category.name.toUpperCase();
    final time = DateFormat('HH:mm:ss.SSS').format(entry.timestamp);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 40,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: color,
                fontFamily: 'monospace',
              ),
            ),
          ),
          const SizedBox(width: 6),
          SizedBox(
            width: 70,
            child: Text(
              time,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontFamily: 'monospace',
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              entry.message,
              style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
              softWrap: true,
            ),
          ),
        ],
      ),
    );
  }

  Color _colorFor(LogCategory cat, BuildContext context) {
    switch (cat) {
      case LogCategory.tx:
        return Colors.blue;
      case LogCategory.rx:
        return Colors.green;
      case LogCategory.ble:
        return Colors.purple;
      case LogCategory.state:
        return Colors.orange;
      case LogCategory.error:
        return Colors.red;
    }
  }
}
