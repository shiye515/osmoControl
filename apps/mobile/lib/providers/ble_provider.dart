import 'dart:async';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:logging/logging.dart';

import '../api/ble_protocol.dart';
import '../models/session_models.dart';
import '../config/device_profiles.dart';

final _log = Logger('BleProvider');

class BleProvider extends ChangeNotifier {
  final List<SessionDevice> _devices = [];
  SessionDevice? _connectedDevice;
  BluetoothDevice? _btDevice;
  BluetoothCharacteristic? _writeChr;
  BluetoothCharacteristic? _notifyChr;
  StreamSubscription<List<ScanResult>>? _scanSub;
  StreamSubscription<List<int>>? _notifySub;
  bool _scanning = false;
  bool _bluetoothEnabled = true;
  String? _latestError;
  final List<Function(Uint8List)> _notifyListeners = [];

  List<SessionDevice> get devices => List.unmodifiable(_devices);
  SessionDevice? get connectedDevice => _connectedDevice;
  bool get scanning => _scanning;
  bool get bluetoothEnabled => _bluetoothEnabled;
  String? get latestError => _latestError;
  bool get isConnected => _btDevice != null && _writeChr != null;

  void addNotifyListener(Function(Uint8List) listener) {
    _notifyListeners.add(listener);
  }

  void removeNotifyListener(Function(Uint8List) listener) {
    _notifyListeners.remove(listener);
  }

  Future<void> startScan() async {
    if (_scanning) return;
    _devices.clear();
    _latestError = null;
    _scanning = true;
    notifyListeners();

    try {
      await FlutterBluePlus.startScan(timeout: const Duration(seconds: 15));
      _scanSub = FlutterBluePlus.onScanResults.listen((results) {
        for (final r in results) {
          final name = r.device.platformName;
          final mac = r.device.remoteId.str;
          if (name.isEmpty) continue;
          final device = inferSessionDevice(name: name, macAddress: mac);
          final exists = _devices.any((d) => d.macAddress == mac);
          if (!exists) {
            _devices.add(device);
            notifyListeners();
          }
        }
      });
    } catch (e) {
      _latestError = e.toString();
      _scanning = false;
      notifyListeners();
    }
  }

  Future<void> stopScan() async {
    await FlutterBluePlus.stopScan();
    await _scanSub?.cancel();
    _scanSub = null;
    _scanning = false;
    notifyListeners();
  }

  Future<void> connect(SessionDevice device) async {
    _latestError = null;
    notifyListeners();

    final btDevice = BluetoothDevice.fromId(device.macAddress);
    try {
      await btDevice.connect(timeout: const Duration(seconds: 15));
      _btDevice = btDevice;
      _connectedDevice = device;
      await _discoverServices();
      notifyListeners();
    } catch (e) {
      _latestError = e.toString();
      _btDevice = null;
      _connectedDevice = null;
      notifyListeners();
      rethrow;
    }
  }

  Future<void> disconnect() async {
    await _notifySub?.cancel();
    _notifySub = null;
    await _btDevice?.disconnect();
    _btDevice = null;
    _writeChr = null;
    _notifyChr = null;
    _connectedDevice = null;
    notifyListeners();
  }

  Future<void> _discoverServices() async {
    if (_btDevice == null) return;
    final services = await _btDevice!.discoverServices();
    final targetServiceId = BleUuids.serviceUuid.toLowerCase();
    for (final svc in services) {
      if (svc.uuid.str.toLowerCase() == targetServiceId ||
          svc.uuid.str.toLowerCase().contains('fff0')) {
        for (final chr in svc.characteristics) {
          final cid = chr.uuid.str.toLowerCase();
          if (cid.contains('fff6')) {
            _writeChr = chr;
          } else if (cid.contains('fff7')) {
            _notifyChr = chr;
          }
        }
      }
    }

    if (_notifyChr != null) {
      await _notifyChr!.setNotifyValue(true);
      _notifySub = _notifyChr!.onValueReceived.listen((data) {
        final bytes = Uint8List.fromList(data);
        for (final listener in List.of(_notifyListeners)) {
          listener(bytes);
        }
      });
    }
  }

  Future<void> writeBytes(Uint8List bytes) async {
    if (_writeChr == null) {
      throw Exception('Not connected or write characteristic not found');
    }
    try {
      await _writeChr!.write(bytes, withoutResponse: false);
    } catch (e) {
      _log.warning('Write failed: $e');
      rethrow;
    }
  }

  @override
  void dispose() {
    _scanSub?.cancel();
    _notifySub?.cancel();
    super.dispose();
  }
}
