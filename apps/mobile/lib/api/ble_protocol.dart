import 'dart:typed_data';

/// DJI RSDK BLE service and characteristic UUIDs
class BleUuids {
  static const String serviceUuid = '0000FFF0-0000-1000-8000-00805F9B34FB';
  static const String writeCharUuid = '0000FFF6-0000-1000-8000-00805F9B34FB';
  static const String notifyCharUuid = '0000FFF7-0000-1000-8000-00805F9B34FB';
}

class CommandIds {
  static const int cmdSetCommon = 0x00;
  static const int cmdSetCamera = 0x1D;

  static const int versionQuery = 0x00;
  static const int keyReport = 0x11;
  static const int reboot = 0x16;
  static const int gpsPush = 0x17;
  static const int connection = 0x19;
  static const int powerMode = 0x1A;

  static const int recordControl = 0x03;
  static const int cameraModeSwitch = 0x04;
  static const int cameraStatusSubscription = 0x05;
  static const int cameraStatusPush = 0x02;
  static const int newCameraStatusPush = 0x06;
}

/// Build DJI RSDK frame bytes
Uint8List buildRsdkFrame({
  required int target,
  required int messageId,
  required int cmdSet,
  required int cmdId,
  Uint8List? payload,
}) {
  final p = payload ?? Uint8List(0);
  final len = 11 + p.length;
  final buf = ByteData(len);

  buf.setUint8(0, 0x55); // magic
  buf.setUint16(1, len, Endian.little); // length
  buf.setUint8(3, 0x04); // version
  buf.setUint8(4, target & 0xFF);
  buf.setUint8(5, (target >> 8) & 0xFF);
  buf.setUint8(6, messageId & 0xFF);
  buf.setUint8(7, (messageId >> 8) & 0xFF);
  buf.setUint8(8, 0x00); // flags request
  buf.setUint8(9, cmdSet);
  buf.setUint8(10, cmdId);
  for (int i = 0; i < p.length; i++) {
    buf.setUint8(11 + i, p[i]);
  }

  final bytes = buf.buffer.asUint8List();
  final crc = _crc16(bytes, 0, len - 2);
  bytes[len - 2] = crc & 0xFF;
  bytes[len - 1] = (crc >> 8) & 0xFF;
  return bytes;
}

int _crc16(Uint8List data, int offset, int length) {
  int crc = 0xFFFF;
  for (int i = offset; i < offset + length; i++) {
    crc ^= data[i];
    for (int j = 0; j < 8; j++) {
      if ((crc & 0x0001) != 0) {
        crc = (crc >> 1) ^ 0xA001;
      } else {
        crc >>= 1;
      }
    }
  }
  return crc;
}

Uint8List buildHandshakePayload(int controllerDeviceId) {
  final buf = ByteData(8);
  buf.setUint32(0, controllerDeviceId, Endian.little);
  buf.setUint32(4, 0x00000001, Endian.little);
  return buf.buffer.asUint8List();
}

Uint8List buildRecordPayload(bool startRecording) {
  return Uint8List.fromList([startRecording ? 0x01 : 0x02]);
}

Uint8List buildModeSwitchPayload(int mode) {
  return Uint8List.fromList([mode & 0xFF]);
}

Uint8List buildGpsPayload({
  required double latitude,
  required double longitude,
  required double altitudeMeters,
}) {
  final buf = ByteData(24);
  buf.setFloat64(0, latitude, Endian.little);
  buf.setFloat64(8, longitude, Endian.little);
  buf.setFloat64(16, altitudeMeters, Endian.little);
  return buf.buffer.asUint8List();
}

Uint8List buildPowerModePayload(int powerMode) {
  return Uint8List.fromList([powerMode & 0xFF]);
}

Uint8List buildKeyReportPayload(int key) {
  return Uint8List.fromList([key & 0xFF, 0x00]);
}
