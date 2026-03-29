import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/session_models.dart';
import '../providers/session_provider.dart';
import '../providers/ble_provider.dart';
import '../providers/gps_provider.dart';
import '../ui/connection_strip.dart';
import '../ui/section_card.dart';
import '../ui/action_button.dart';
import '../ui/mode_selector.dart';
import '../ui/gps_panel.dart';
import '../ui/device_actions_panel.dart';
import 'scan_sheet.dart';

class WorkbenchScreen extends StatelessWidget {
  const WorkbenchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionProvider>();
    final ble = context.watch<BleProvider>();
    final gps = context.watch<GpsProvider>();
    final status = session.status;
    final camera = session.cameraStatus;
    final caps = status.connectedProfile?.capabilities;
    final protocolReady = status.protocolReady;

    return Scaffold(
      appBar: AppBar(title: const Text('欧思魔控'), centerTitle: true),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            ConnectionStrip(
              status: status,
              onTap: () => _showScanSheet(context),
            ),
            const SizedBox(height: 12),
            if (caps != null && caps.supportsWorkbench) ...[
              if (caps.supportsDirectRecord || caps.supportsRecordKey)
                SectionCard(
                  title: '录制控制',
                  child: Column(
                    children: [
                      _RecordStatusRow(camera: camera),
                      const SizedBox(height: 8),
                      if (caps.supportsDirectRecord)
                        ActionButton(
                          label: camera.recording ? '停止录制' : '开始录制',
                          icon: camera.recording ? Icons.stop : Icons.fiber_manual_record,
                          color: camera.recording ? Colors.red : null,
                          enabled: protocolReady,
                          onPressed: () => session.toggleRecording(),
                        ),
                      if (caps.supportsRecordKey)
                        ActionButton(
                          label: '录制键',
                          icon: Icons.radio_button_checked,
                          enabled: protocolReady,
                          onPressed: () => session.reportRecordKeyClick(),
                        ),
                    ],
                  ),
                ),
              const SizedBox(height: 12),
              if (caps.supportsModeSwitch)
                SectionCard(
                  title: '模式切换',
                  child: ModeSelector(
                    profile: status.connectedProfile!,
                    enabled: protocolReady,
                    onModeSelected: (m) => session.switchMode(m),
                  ),
                ),
              const SizedBox(height: 12),
              if (caps.supportsGpsPush)
                SectionCard(
                  title: 'GPS 推送',
                  child: GpsPanel(
                    status: status,
                    gps: gps,
                    onPushGps: () {
                      final p = gps.lastPoint;
                      if (p != null) {
                        session.pushGps(
                          latitude: p.latitude,
                          longitude: p.longitude,
                          altitudeMeters: p.altitudeMeters,
                        );
                      }
                    },
                    onSetAutoPush: (v) => session.setGpsAutoPushEnabled(v),
                    onSetAutoPushHz: (v) => session.setGpsAutoPushHz(v),
                  ),
                ),
              const SizedBox(height: 12),
              SectionCard(
                title: '设备操作',
                child: DeviceActionsPanel(
                  caps: caps,
                  status: status,
                  enabled: protocolReady,
                  onSleep: () => session.sleep(),
                  onWake: () => session.wake(),
                  onWakeAndSnapshot: () => session.wakeAndSnapshot(),
                  onVersion: () => session.requestVersion(),
                  onQsKey: () => session.reportQsKeyClick(),
                  onSnapshot: () => session.reportSnapshotKeyClick(),
                  onReboot: () => session.rebootCamera(),
                  onSubscribe: () => session.subscribeStatus(),
                ),
              ),
              const SizedBox(height: 12),
              _StatusOverviewCard(status: status, camera: camera),
            ] else
              Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 48),
                  child: Text(
                    status.connectedDevice == null ? '请先连接设备' : '该设备仅支持调试台',
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _showScanSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => const ScanSheet(),
    );
  }
}

class _RecordStatusRow extends StatelessWidget {
  final CameraStatusSnapshot camera;
  const _RecordStatusRow({required this.camera});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(
          Icons.circle,
          size: 10,
          color: camera.recording ? Colors.red : Colors.grey,
        ),
        const SizedBox(width: 8),
        Text(camera.recording
            ? '录制中 ${_fmt(camera.recordTimeSeconds)}'
            : '${camera.modeLabel} · ${camera.stateLabel}'),
        const Spacer(),
        Text('🔋 ${camera.batteryPercent}%'),
      ],
    );
  }

  String _fmt(int secs) {
    final m = (secs ~/ 60).toString().padLeft(2, '0');
    final s = (secs % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }
}

class _StatusOverviewCard extends StatelessWidget {
  final SessionStatus status;
  final CameraStatusSnapshot camera;
  const _StatusOverviewCard({required this.status, required this.camera});

  @override
  Widget build(BuildContext context) {
    final items = <_StatusItem>[
      _StatusItem('版本', status.latestVersion ?? '-'),
      _StatusItem('握手', status.handshakeStage.name),
      _StatusItem('电量', '${camera.batteryPercent}%'),
      _StatusItem('剩余容量', '${camera.remainCapacityMb} MB'),
      _StatusItem('剩余时间', '${camera.remainTimeSeconds}s'),
      _StatusItem('最后推GPS', status.lastGpsCoordinate ?? '-'),
      _StatusItem('最后错误', status.latestError ?? '-'),
    ];
    return SectionCard(
      title: '状态总览',
      child: Column(
        children: items.map((i) => _StatusRow(item: i)).toList(),
      ),
    );
  }
}

class _StatusItem {
  final String label;
  final String value;
  const _StatusItem(this.label, this.value);
}

class _StatusRow extends StatelessWidget {
  final _StatusItem item;
  const _StatusRow({required this.item});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 100,
            child: Text(
              item.label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
          ),
          Expanded(
            child: Text(
              item.value,
              style: Theme.of(context).textTheme.bodyMedium,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
