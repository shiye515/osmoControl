import 'package:flutter/material.dart';

import '../models/session_models.dart';
import '../utils/mode_labels.dart';

class ModeSelector extends StatelessWidget {
  final DeviceProfile profile;
  final bool enabled;
  final void Function(int) onModeSelected;

  const ModeSelector({
    super.key,
    required this.profile,
    required this.enabled,
    required this.onModeSelected,
  });

  @override
  Widget build(BuildContext context) {
    final modes = profile.supportedModes.toList();
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: modes.map((m) {
        return ActionChip(
          label: Text(modeLabel(profile.cameraFamily, m)),
          onPressed: enabled ? () => onModeSelected(m) : null,
        );
      }).toList(),
    );
  }
}
