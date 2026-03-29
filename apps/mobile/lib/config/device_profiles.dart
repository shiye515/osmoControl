import '../models/session_models.dart';

const int _kAction4DeviceId = 0xFF33;
const int _kAction5ProDeviceId = 0xFF44;
const int _kAction6DeviceId = 0xFF55;
const int _kOsmo360DeviceId = 0xFF66;

final Set<int> _kActionModes = {0x00, 0x01, 0x02, 0x05, 0x0A, 0x28, 0x34};
final Set<int> _kOsmo360Modes = {0x01, 0x05, 0x38, 0x3A, 0x3C, 0x3F, 0x41, 0x43, 0x44, 0x4A};

const DeviceCapabilities _kActionCapabilities = DeviceCapabilities(
  supportsWorkbench: true,
  supportsRecordKey: true,
  supportsDirectRecord: true,
  supportsModeSwitch: true,
  supportsGpsPush: true,
  supportsSleep: true,
  supportsWake: true,
  supportsWakeAndSnapshot: true,
  supportsVersionQuery: true,
  supportsStateSubscribe: true,
  supportsReboot: true,
  supportsQsKey: true,
  supportsSnapshotKey: false,
  supportsDebugConsole: true,
  statusPresentationStyle: StatusPresentationStyle.actionStandard,
);

const DeviceCapabilities _kDebugOnlyCapabilities = DeviceCapabilities(
  supportsWorkbench: false,
  supportsRecordKey: false,
  supportsDirectRecord: false,
  supportsModeSwitch: false,
  supportsGpsPush: false,
  supportsSleep: false,
  supportsWake: false,
  supportsWakeAndSnapshot: false,
  supportsVersionQuery: true,
  supportsStateSubscribe: false,
  supportsReboot: false,
  supportsQsKey: false,
  supportsSnapshotKey: false,
  supportsDebugConsole: true,
  statusPresentationStyle: StatusPresentationStyle.debugOnly,
);

const DeviceCapabilities _kUnknownCapabilities = DeviceCapabilities(
  supportsWorkbench: false,
  supportsRecordKey: false,
  supportsDirectRecord: false,
  supportsModeSwitch: false,
  supportsGpsPush: false,
  supportsSleep: false,
  supportsWake: false,
  supportsWakeAndSnapshot: false,
  supportsVersionQuery: false,
  supportsStateSubscribe: false,
  supportsReboot: false,
  supportsQsKey: false,
  supportsSnapshotKey: false,
  supportsDebugConsole: false,
  statusPresentationStyle: StatusPresentationStyle.debugOnly,
);

SessionDevice inferSessionDevice({
  required String name,
  required String macAddress,
  List<int>? manufacturerData,
}) {
  final normalized = name.trim().toLowerCase();
  final hasRsdkSig = _hasDjiRsdkSignature(manufacturerData);

  _ScanIdentity identity;
  if (normalized.contains('pocket 3')) {
    identity = const _ScanIdentity(
      deviceId: 0,
      protocolFamily: ProtocolFamily.pocket3Duml,
      cameraFamily: CameraFamily.pocket3,
      workbenchSupported: false,
    );
  } else if (normalized.contains('action 4')) {
    identity = const _ScanIdentity(
      deviceId: _kAction4DeviceId,
      protocolFamily: ProtocolFamily.djiRsdkAction,
      cameraFamily: CameraFamily.action4,
      workbenchSupported: true,
    );
  } else if (normalized.contains('action 5')) {
    identity = const _ScanIdentity(
      deviceId: _kAction5ProDeviceId,
      protocolFamily: ProtocolFamily.djiRsdkAction,
      cameraFamily: CameraFamily.action5Pro,
      workbenchSupported: true,
    );
  } else if (normalized.contains('action 6')) {
    identity = const _ScanIdentity(
      deviceId: _kAction6DeviceId,
      protocolFamily: ProtocolFamily.djiRsdkAction,
      cameraFamily: CameraFamily.action6,
      workbenchSupported: true,
    );
  } else if (normalized.contains('osmo 360') || normalized.contains('360')) {
    identity = const _ScanIdentity(
      deviceId: _kOsmo360DeviceId,
      protocolFamily: ProtocolFamily.djiRsdkAction,
      cameraFamily: CameraFamily.osmo360,
      workbenchSupported: true,
    );
  } else if (hasRsdkSig || normalized.contains('osmo') || normalized.contains('action')) {
    identity = const _ScanIdentity(
      deviceId: 0,
      protocolFamily: ProtocolFamily.djiRsdkAction,
      cameraFamily: CameraFamily.unknown,
      workbenchSupported: false,
    );
  } else {
    identity = const _ScanIdentity(
      deviceId: 0,
      protocolFamily: ProtocolFamily.unknown,
      cameraFamily: CameraFamily.unknown,
      workbenchSupported: false,
    );
  }

  return SessionDevice(
    name: name.isEmpty ? 'DJI Camera' : name,
    macAddress: macAddress,
    deviceId: identity.deviceId,
    inferredProtocolFamily: identity.protocolFamily,
    inferredCameraFamily: identity.cameraFamily,
    workbenchSupported: identity.workbenchSupported,
  );
}

DeviceProfile? resolveConnectedProfile({
  SessionDevice? device,
  int? handshakeDeviceId,
  String? productId,
}) {
  if (device == null) return null;

  final resolvedId = handshakeDeviceId ?? device.deviceId;
  final normalizedProductId = productId?.trim().isEmpty == true ? null : productId?.trim();

  CameraFamily resolvedFamily;
  switch (resolvedId) {
    case _kAction4DeviceId:
      resolvedFamily = CameraFamily.action4;
    case _kAction5ProDeviceId:
      resolvedFamily = CameraFamily.action5Pro;
    case _kAction6DeviceId:
      resolvedFamily = CameraFamily.action6;
    case _kOsmo360DeviceId:
      resolvedFamily = CameraFamily.osmo360;
    default:
      resolvedFamily = device.inferredCameraFamily;
  }

  ProtocolFamily resolvedProtocol;
  if (resolvedFamily == CameraFamily.pocket3) {
    resolvedProtocol = ProtocolFamily.pocket3Duml;
  } else if (resolvedFamily != CameraFamily.unknown) {
    resolvedProtocol = ProtocolFamily.djiRsdkAction;
  } else if (device.inferredProtocolFamily != ProtocolFamily.unknown) {
    resolvedProtocol = device.inferredProtocolFamily;
  } else {
    resolvedProtocol = ProtocolFamily.unknown;
  }

  final capabilities = _capabilitiesFor(resolvedProtocol, resolvedFamily);
  final supportedModes = _modesFor(resolvedFamily);

  final displayName = normalizedProductId ??
      (device.name.isNotEmpty ? device.name : _displayNameFor(resolvedFamily));

  return DeviceProfile(
    protocolFamily: resolvedProtocol,
    cameraFamily: resolvedFamily,
    deviceId: (resolvedId != 0) ? resolvedId : null,
    productId: normalizedProductId,
    displayName: displayName,
    capabilities: capabilities,
    supportedModes: supportedModes,
  );
}

DeviceCapabilities _capabilitiesFor(ProtocolFamily protocol, CameraFamily camera) {
  if (protocol == ProtocolFamily.pocket3Duml) return _kDebugOnlyCapabilities;
  if (camera == CameraFamily.action4 ||
      camera == CameraFamily.action5Pro ||
      camera == CameraFamily.action6) {
    return _kActionCapabilities;
  }
  if (camera == CameraFamily.osmo360) {
    return _kActionCapabilities.copyWith(
      statusPresentationStyle: StatusPresentationStyle.osmo360,
    );
  }
  if (protocol == ProtocolFamily.djiRsdkAction) return _kDebugOnlyCapabilities;
  return _kUnknownCapabilities;
}

Set<int> _modesFor(CameraFamily camera) {
  if (camera == CameraFamily.osmo360) return _kOsmo360Modes;
  return _kActionModes;
}

String _displayNameFor(CameraFamily camera) {
  switch (camera) {
    case CameraFamily.action4:
      return 'Osmo Action 4';
    case CameraFamily.action5Pro:
      return 'Osmo Action 5 Pro';
    case CameraFamily.action6:
      return 'Osmo Action 6';
    case CameraFamily.osmo360:
      return 'Osmo 360';
    case CameraFamily.pocket3:
      return 'Osmo Pocket 3';
    case CameraFamily.unknown:
      return 'DJI Camera';
  }
}

bool _hasDjiRsdkSignature(List<int>? data) {
  if (data == null || data.length < 5) return false;
  return (data[0] & 0xFF) == 0xAA &&
      (data[1] & 0xFF) == 0x08 &&
      (data[4] & 0xFF) == 0xFA;
}

class _ScanIdentity {
  final int deviceId;
  final ProtocolFamily protocolFamily;
  final CameraFamily cameraFamily;
  final bool workbenchSupported;
  const _ScanIdentity({
    required this.deviceId,
    required this.protocolFamily,
    required this.cameraFamily,
    required this.workbenchSupported,
  });
}
