import 'dart:async';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:logging/logging.dart';

import '../api/ble_protocol.dart';
import '../models/session_models.dart';
import '../config/device_profiles.dart';
import 'ble_provider.dart';

final _log = Logger('SessionProvider');

class SessionProvider extends ChangeNotifier {
  final BleProvider _ble;
  SessionStatus _status = const SessionStatus();
  CameraStatusSnapshot _cameraStatus = const CameraStatusSnapshot();
  final List<SessionLogEntry> _logs = [];
  int _msgId = 0;

  SessionProvider(this._ble) {
    _ble.addNotifyListener(_onNotify);
  }

  SessionStatus get status => _status;
  CameraStatusSnapshot get cameraStatus => _cameraStatus;
  List<SessionLogEntry> get logs => List.unmodifiable(_logs);

  int get _nextMsgId => (_msgId = (_msgId + 1) & 0xFFFF);

  void _addLog(LogCategory category, String message) {
    _logs.insert(0, SessionLogEntry(category: category, message: message));
    if (_logs.length > 500) _logs.removeLast();
    notifyListeners();
  }

  void _updateStatus(SessionStatus Function(SessionStatus) updater) {
    _status = updater(_status);
    notifyListeners();
  }

  Future<void> startScan() async {
    _updateStatus((s) => s.copyWith(scanning: true));
    try {
      await _ble.startScan();
    } catch (e) {
      _updateStatus((s) => s.copyWith(
            scanning: false,
            latestError: () => e.toString(),
          ));
    }
  }

  Future<void> stopScan() async {
    await _ble.stopScan();
    _updateStatus((s) => s.copyWith(scanning: false));
  }

  Future<void> connect(SessionDevice device) async {
    _updateStatus((s) => s.copyWith(
          connectedDevice: () => device,
          handshakeStage: HandshakeStage.idle,
          protocolReady: false,
        ));
    try {
      await _ble.connect(device);
      await _performHandshake(device);
    } catch (e) {
      _addLog(LogCategory.error, 'Connect failed: $e');
      _updateStatus((s) => s.copyWith(
            connectedDevice: () => null,
            connectedProfile: () => null,
            latestError: () => e.toString(),
          ));
    }
  }

  Future<void> _performHandshake(SessionDevice device) async {
    _updateStatus((s) => s.copyWith(handshakeStage: HandshakeStage.requestSent));
    final payload = buildHandshakePayload(_status.controllerDeviceId);
    final frame = buildRsdkFrame(
      target: device.deviceId,
      messageId: _nextMsgId,
      cmdSet: CommandIds.cmdSetCommon,
      cmdId: CommandIds.connection,
      payload: payload,
    );
    _addLog(LogCategory.tx, 'Handshake → ${_hexString(frame)}');
    await _ble.writeBytes(frame);
  }

  Future<void> disconnect() async {
    await _ble.disconnect();
    _updateStatus((s) => SessionStatus(
          mode: s.mode,
          bluetoothEnabled: s.bluetoothEnabled,
          controllerDeviceId: s.controllerDeviceId,
        ));
    _addLog(LogCategory.state, 'Disconnected');
  }

  Future<void> requestVersion() async {
    await _sendCommand(
      cmdSet: CommandIds.cmdSetCommon,
      cmdId: CommandIds.versionQuery,
      resultKey: 'lastVersionResult',
    );
  }

  Future<void> rebootCamera() async {
    await _sendCommand(
      cmdSet: CommandIds.cmdSetCommon,
      cmdId: CommandIds.reboot,
      resultKey: 'lastRebootResult',
    );
  }

  Future<void> toggleRecording() async {
    final payload = buildRecordPayload(!_cameraStatus.recording);
    await _sendCommand(
      cmdSet: CommandIds.cmdSetCamera,
      cmdId: CommandIds.recordControl,
      payload: payload,
      resultKey: 'lastRecordResult',
    );
  }

  Future<void> switchMode(int mode) async {
    final payload = buildModeSwitchPayload(mode);
    await _sendCommand(
      cmdSet: CommandIds.cmdSetCamera,
      cmdId: CommandIds.cameraModeSwitch,
      payload: payload,
      resultKey: 'lastModeSwitchResult',
    );
  }

  Future<void> subscribeStatus() async {
    await _sendCommand(
      cmdSet: CommandIds.cmdSetCamera,
      cmdId: CommandIds.cameraStatusSubscription,
      resultKey: 'lastSubscribeResult',
    );
  }

  Future<void> pushGps({
    required double latitude,
    required double longitude,
    required double altitudeMeters,
  }) async {
    final payload = buildGpsPayload(
      latitude: latitude,
      longitude: longitude,
      altitudeMeters: altitudeMeters,
    );
    await _sendCommand(
      cmdSet: CommandIds.cmdSetCommon,
      cmdId: CommandIds.gpsPush,
      payload: payload,
      resultKey: 'lastGpsResult',
    );
    _updateStatus((s) => s.copyWith(
          lastGpsCoordinate: () => '${latitude.toStringAsFixed(4)}, ${longitude.toStringAsFixed(4)}',
          lastGpsAltitudeMeters: () => altitudeMeters,
          lastGpsSentAtMs: () => DateTime.now().millisecondsSinceEpoch,
        ));
  }

  Future<void> sleep() async {
    final payload = buildPowerModePayload(0x02);
    await _sendCommand(
      cmdSet: CommandIds.cmdSetCommon,
      cmdId: CommandIds.powerMode,
      payload: payload,
      resultKey: 'lastSleepResult',
    );
    _updateStatus((s) => s.copyWith(sleeping: true));
  }

  Future<void> wake() async {
    final payload = buildPowerModePayload(0x00);
    await _sendCommand(
      cmdSet: CommandIds.cmdSetCommon,
      cmdId: CommandIds.powerMode,
      payload: payload,
      resultKey: 'lastWakeResult',
    );
    _updateStatus((s) => s.copyWith(sleeping: false));
  }

  Future<void> wakeAndSnapshot() async {
    await wake();
    await Future.delayed(const Duration(milliseconds: 300));
    await reportSnapshotKeyClick();
  }

  Future<void> reportRecordKeyClick() async {
    final payload = buildKeyReportPayload(0x01);
    await _sendCommand(
      cmdSet: CommandIds.cmdSetCommon,
      cmdId: CommandIds.keyReport,
      payload: payload,
      resultKey: 'lastKeyReportResult',
    );
  }

  Future<void> reportQsKeyClick() async {
    final payload = buildKeyReportPayload(0x02);
    await _sendCommand(
      cmdSet: CommandIds.cmdSetCommon,
      cmdId: CommandIds.keyReport,
      payload: payload,
      resultKey: 'lastKeyReportResult',
    );
  }

  Future<void> reportSnapshotKeyClick() async {
    final payload = buildKeyReportPayload(0x03);
    await _sendCommand(
      cmdSet: CommandIds.cmdSetCommon,
      cmdId: CommandIds.keyReport,
      payload: payload,
      resultKey: 'lastKeyReportResult',
    );
  }

  Future<void> sendManualCommand(String hex) async {
    final cleaned = hex.replaceAll(RegExp(r'\s'), '').toUpperCase();
    if (cleaned.length % 2 != 0) {
      _addLog(LogCategory.error, 'Invalid hex: $hex');
      return;
    }
    final bytes = Uint8List(cleaned.length ~/ 2);
    for (int i = 0; i < bytes.length; i++) {
      bytes[i] = int.parse(cleaned.substring(i * 2, i * 2 + 2), radix: 16);
    }
    _addLog(LogCategory.tx, 'Manual TX → $cleaned');
    try {
      await _ble.writeBytes(bytes);
    } catch (e) {
      _addLog(LogCategory.error, 'TX failed: $e');
    }
  }

  Future<void> setHandshakeVerifyMode(int mode) async {
    _updateStatus((s) => s.copyWith(handshakeVerifyMode: mode));
  }

  Future<void> setGpsAutoPushEnabled(bool enabled) async {
    _updateStatus((s) => s.copyWith(gpsAutoPushEnabled: enabled));
  }

  Future<void> setGpsAutoPushHz(int hz) async {
    _updateStatus((s) => s.copyWith(gpsAutoPushHz: hz));
  }

  Future<void> setGpsLocationRequestHz(int hz) async {
    _updateStatus((s) => s.copyWith(gpsLocationRequestHz: hz));
  }

  Future<void> _sendCommand({
    required int cmdSet,
    required int cmdId,
    Uint8List? payload,
    String? resultKey,
  }) async {
    final device = _status.connectedDevice;
    if (device == null) {
      _addLog(LogCategory.error, 'No device connected');
      return;
    }

    final frame = buildRsdkFrame(
      target: device.deviceId,
      messageId: _nextMsgId,
      cmdSet: cmdSet,
      cmdId: cmdId,
      payload: payload,
    );
    final hexStr = _hexString(frame);
    _addLog(LogCategory.tx, 'TX → $hexStr');
    try {
      await _ble.writeBytes(frame);
      _addLog(LogCategory.tx, 'OK');
    } catch (e) {
      _addLog(LogCategory.error, 'TX error: $e');
    }
  }

  void _onNotify(Uint8List bytes) {
    final hexStr = _hexString(bytes);
    _addLog(LogCategory.rx, 'RX ← $hexStr');
    _parseIncoming(bytes);
  }

  void _parseIncoming(Uint8List bytes) {
    if (bytes.length < 11) return;
    if (bytes[0] != 0x55) return;
    final cmdSet = bytes[9];
    final cmdId = bytes[10];

    if (cmdSet == CommandIds.cmdSetCommon && cmdId == CommandIds.connection) {
      _updateStatus((s) => s.copyWith(
            handshakeStage: HandshakeStage.completed,
            protocolReady: true,
            connectedProfile: () => resolveConnectedProfile(device: s.connectedDevice),
          ));
      _addLog(LogCategory.state, 'Handshake completed');
    } else if (cmdSet == CommandIds.cmdSetCamera &&
        (cmdId == CommandIds.cameraStatusPush || cmdId == CommandIds.newCameraStatusPush)) {
      _parseCameraStatus(bytes.sublist(11));
    }
  }

  void _parseCameraStatus(Uint8List payload) {
    if (payload.isEmpty) return;
    _cameraStatus = _cameraStatus.copyWith(
      recording: payload.length > 2 ? payload[2] == 0x01 : null,
      batteryPercent: payload.length > 10 ? payload[10] : null,
      lastPushSummary: 'Mode:${payload[0]} State:${payload.length > 1 ? payload[1] : 0}',
      lastPushCommandId: DateTime.now().millisecondsSinceEpoch.toString(),
    );
    notifyListeners();
  }

  String _hexString(Uint8List bytes) {
    return bytes.map((b) => b.toRadixString(16).padLeft(2, '0').toUpperCase()).join(' ');
  }

  @override
  void dispose() {
    _ble.removeNotifyListener(_onNotify);
    super.dispose();
  }
}
