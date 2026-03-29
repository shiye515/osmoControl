import 'package:flutter/material.dart';

import '../models/session_models.dart';

class DeviceActionsPanel extends StatelessWidget {
  final DeviceCapabilities caps;
  final SessionStatus status;
  final bool enabled;
  final VoidCallback onSleep;
  final VoidCallback onWake;
  final VoidCallback onWakeAndSnapshot;
  final VoidCallback onVersion;
  final VoidCallback onQsKey;
  final VoidCallback onSnapshot;
  final VoidCallback onReboot;
  final VoidCallback onSubscribe;

  const DeviceActionsPanel({
    super.key,
    required this.caps,
    required this.status,
    required this.enabled,
    required this.onSleep,
    required this.onWake,
    required this.onWakeAndSnapshot,
    required this.onVersion,
    required this.onQsKey,
    required this.onSnapshot,
    required this.onReboot,
    required this.onSubscribe,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        if (caps.supportsSleep)
          _Chip(label: '休眠', enabled: enabled && !status.sleeping, onTap: onSleep),
        if (caps.supportsWake)
          _Chip(label: '唤醒', enabled: enabled && status.sleeping, onTap: onWake),
        if (caps.supportsWakeAndSnapshot)
          _Chip(label: '唤醒+拍照', enabled: enabled, onTap: onWakeAndSnapshot),
        if (caps.supportsVersionQuery)
          _Chip(label: '查询版本', enabled: enabled, onTap: onVersion),
        if (caps.supportsQsKey)
          _Chip(label: 'QS 键', enabled: enabled, onTap: onQsKey),
        if (caps.supportsSnapshotKey)
          _Chip(label: '拍照键', enabled: enabled, onTap: onSnapshot),
        if (caps.supportsReboot)
          _Chip(label: '重启', enabled: enabled, onTap: onReboot),
        if (caps.supportsStateSubscribe)
          _Chip(label: '订阅状态', enabled: enabled, onTap: onSubscribe),
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  final String label;
  final bool enabled;
  final VoidCallback onTap;

  const _Chip({required this.label, required this.enabled, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      label: Text(label),
      onPressed: enabled ? onTap : null,
    );
  }
}
