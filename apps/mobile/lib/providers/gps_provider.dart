import 'dart:async';
import 'package:flutter/foundation.dart';

class GpsPoint {
  final double latitude;
  final double longitude;
  final double altitudeMeters;
  final double? speedMps;
  final double? bearingDegrees;
  final double? accuracyMeters;
  final DateTime timestamp;

  const GpsPoint({
    required this.latitude,
    required this.longitude,
    required this.altitudeMeters,
    this.speedMps,
    this.bearingDegrees,
    this.accuracyMeters,
    required this.timestamp,
  });
}

class GpsProvider extends ChangeNotifier {
  GpsPoint? _lastPoint;
  bool _active = false;
  String? _lastError;

  GpsPoint? get lastPoint => _lastPoint;
  bool get active => _active;
  String? get lastError => _lastError;
  bool get hasSignal => _lastPoint != null;

  String get coordinateText {
    if (_lastPoint == null) return '无信号';
    return '${_lastPoint!.latitude.toStringAsFixed(4)}, ${_lastPoint!.longitude.toStringAsFixed(4)}';
  }

  void updatePoint(GpsPoint point) {
    _lastPoint = point;
    _active = true;
    notifyListeners();
  }

  void setActive(bool value) {
    _active = value;
    notifyListeners();
  }

  void setError(String error) {
    _lastError = error;
    notifyListeners();
  }
}
