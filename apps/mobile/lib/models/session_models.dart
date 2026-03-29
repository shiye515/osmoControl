enum ProtocolFamily { djiRsdkAction, pocket3Duml, unknown }

enum CameraFamily { action4, action5Pro, action6, osmo360, pocket3, unknown }

enum StatusPresentationStyle { actionStandard, osmo360, debugOnly }

enum SessionTransportMode { fake, real }

enum HandshakeStage { idle, requestSent, cameraConfirmationReceived, completed, rejected }

enum LogCategory { ble, tx, rx, state, error }

class DeviceCapabilities {
  final bool supportsWorkbench;
  final bool supportsRecordKey;
  final bool supportsDirectRecord;
  final bool supportsModeSwitch;
  final bool supportsGpsPush;
  final bool supportsSleep;
  final bool supportsWake;
  final bool supportsWakeAndSnapshot;
  final bool supportsVersionQuery;
  final bool supportsStateSubscribe;
  final bool supportsReboot;
  final bool supportsQsKey;
  final bool supportsSnapshotKey;
  final bool supportsDebugConsole;
  final StatusPresentationStyle statusPresentationStyle;

  const DeviceCapabilities({
    required this.supportsWorkbench,
    required this.supportsRecordKey,
    required this.supportsDirectRecord,
    required this.supportsModeSwitch,
    required this.supportsGpsPush,
    required this.supportsSleep,
    required this.supportsWake,
    required this.supportsWakeAndSnapshot,
    required this.supportsVersionQuery,
    required this.supportsStateSubscribe,
    required this.supportsReboot,
    required this.supportsQsKey,
    required this.supportsSnapshotKey,
    required this.supportsDebugConsole,
    required this.statusPresentationStyle,
  });

  DeviceCapabilities copyWith({
    bool? supportsWorkbench,
    bool? supportsRecordKey,
    bool? supportsDirectRecord,
    bool? supportsModeSwitch,
    bool? supportsGpsPush,
    bool? supportsSleep,
    bool? supportsWake,
    bool? supportsWakeAndSnapshot,
    bool? supportsVersionQuery,
    bool? supportsStateSubscribe,
    bool? supportsReboot,
    bool? supportsQsKey,
    bool? supportsSnapshotKey,
    bool? supportsDebugConsole,
    StatusPresentationStyle? statusPresentationStyle,
  }) {
    return DeviceCapabilities(
      supportsWorkbench: supportsWorkbench ?? this.supportsWorkbench,
      supportsRecordKey: supportsRecordKey ?? this.supportsRecordKey,
      supportsDirectRecord: supportsDirectRecord ?? this.supportsDirectRecord,
      supportsModeSwitch: supportsModeSwitch ?? this.supportsModeSwitch,
      supportsGpsPush: supportsGpsPush ?? this.supportsGpsPush,
      supportsSleep: supportsSleep ?? this.supportsSleep,
      supportsWake: supportsWake ?? this.supportsWake,
      supportsWakeAndSnapshot: supportsWakeAndSnapshot ?? this.supportsWakeAndSnapshot,
      supportsVersionQuery: supportsVersionQuery ?? this.supportsVersionQuery,
      supportsStateSubscribe: supportsStateSubscribe ?? this.supportsStateSubscribe,
      supportsReboot: supportsReboot ?? this.supportsReboot,
      supportsQsKey: supportsQsKey ?? this.supportsQsKey,
      supportsSnapshotKey: supportsSnapshotKey ?? this.supportsSnapshotKey,
      supportsDebugConsole: supportsDebugConsole ?? this.supportsDebugConsole,
      statusPresentationStyle: statusPresentationStyle ?? this.statusPresentationStyle,
    );
  }
}

class DeviceProfile {
  final ProtocolFamily protocolFamily;
  final CameraFamily cameraFamily;
  final int? deviceId;
  final String? productId;
  final String displayName;
  final DeviceCapabilities capabilities;
  final Set<int> supportedModes;

  const DeviceProfile({
    required this.protocolFamily,
    required this.cameraFamily,
    this.deviceId,
    this.productId,
    required this.displayName,
    required this.capabilities,
    required this.supportedModes,
  });
}

class SessionDevice {
  final String name;
  final String macAddress;
  final int deviceId;
  final ProtocolFamily inferredProtocolFamily;
  final CameraFamily inferredCameraFamily;
  final bool workbenchSupported;

  const SessionDevice({
    required this.name,
    required this.macAddress,
    required this.deviceId,
    this.inferredProtocolFamily = ProtocolFamily.unknown,
    this.inferredCameraFamily = CameraFamily.unknown,
    this.workbenchSupported = true,
  });
}

class CameraStatusSnapshot {
  final int mode;
  final int state;
  final String modeLabel;
  final String stateLabel;
  final bool recording;
  final int videoResolution;
  final int fpsIndex;
  final int eisMode;
  final int recordTimeSeconds;
  final int photoRatio;
  final int realTimeCountdownSeconds;
  final int timelapseIntervalDeciSeconds;
  final int timelapseDurationSeconds;
  final int powerMode;
  final String powerModeLabel;
  final int batteryPercent;
  final int remainCapacityMb;
  final int remainPhotoCount;
  final int remainTimeSeconds;
  final int userMode;
  final int cameraModeNextFlag;
  final int temperatureState;
  final int photoCountdownMilliseconds;
  final int loopRecordSeconds;
  final String detail;
  final String modeName;
  final String modeParameters;
  final String lastPushCommandId;
  final String lastPushSummary;

  const CameraStatusSnapshot({
    this.mode = 0x01,
    this.state = 0x01,
    this.modeLabel = 'Video',
    this.stateLabel = 'Preview',
    this.recording = false,
    this.videoResolution = 0,
    this.fpsIndex = 0,
    this.eisMode = 0,
    this.recordTimeSeconds = 0,
    this.photoRatio = 0,
    this.realTimeCountdownSeconds = 0,
    this.timelapseIntervalDeciSeconds = 0,
    this.timelapseDurationSeconds = 0,
    this.powerMode = 0,
    this.powerModeLabel = 'Awake',
    this.batteryPercent = 100,
    this.remainCapacityMb = 0,
    this.remainPhotoCount = 0,
    this.remainTimeSeconds = 0,
    this.userMode = 0,
    this.cameraModeNextFlag = 0,
    this.temperatureState = 0,
    this.photoCountdownMilliseconds = 0,
    this.loopRecordSeconds = 0,
    this.detail = 'Idle',
    this.modeName = '',
    this.modeParameters = '',
    this.lastPushCommandId = '-',
    this.lastPushSummary = 'No push yet',
  });

  CameraStatusSnapshot copyWith({
    int? mode,
    int? state,
    String? modeLabel,
    String? stateLabel,
    bool? recording,
    int? videoResolution,
    int? fpsIndex,
    int? eisMode,
    int? recordTimeSeconds,
    int? photoRatio,
    int? realTimeCountdownSeconds,
    int? timelapseIntervalDeciSeconds,
    int? timelapseDurationSeconds,
    int? powerMode,
    String? powerModeLabel,
    int? batteryPercent,
    int? remainCapacityMb,
    int? remainPhotoCount,
    int? remainTimeSeconds,
    int? userMode,
    int? cameraModeNextFlag,
    int? temperatureState,
    int? photoCountdownMilliseconds,
    int? loopRecordSeconds,
    String? detail,
    String? modeName,
    String? modeParameters,
    String? lastPushCommandId,
    String? lastPushSummary,
  }) {
    return CameraStatusSnapshot(
      mode: mode ?? this.mode,
      state: state ?? this.state,
      modeLabel: modeLabel ?? this.modeLabel,
      stateLabel: stateLabel ?? this.stateLabel,
      recording: recording ?? this.recording,
      videoResolution: videoResolution ?? this.videoResolution,
      fpsIndex: fpsIndex ?? this.fpsIndex,
      eisMode: eisMode ?? this.eisMode,
      recordTimeSeconds: recordTimeSeconds ?? this.recordTimeSeconds,
      photoRatio: photoRatio ?? this.photoRatio,
      realTimeCountdownSeconds: realTimeCountdownSeconds ?? this.realTimeCountdownSeconds,
      timelapseIntervalDeciSeconds: timelapseIntervalDeciSeconds ?? this.timelapseIntervalDeciSeconds,
      timelapseDurationSeconds: timelapseDurationSeconds ?? this.timelapseDurationSeconds,
      powerMode: powerMode ?? this.powerMode,
      powerModeLabel: powerModeLabel ?? this.powerModeLabel,
      batteryPercent: batteryPercent ?? this.batteryPercent,
      remainCapacityMb: remainCapacityMb ?? this.remainCapacityMb,
      remainPhotoCount: remainPhotoCount ?? this.remainPhotoCount,
      remainTimeSeconds: remainTimeSeconds ?? this.remainTimeSeconds,
      userMode: userMode ?? this.userMode,
      cameraModeNextFlag: cameraModeNextFlag ?? this.cameraModeNextFlag,
      temperatureState: temperatureState ?? this.temperatureState,
      photoCountdownMilliseconds: photoCountdownMilliseconds ?? this.photoCountdownMilliseconds,
      loopRecordSeconds: loopRecordSeconds ?? this.loopRecordSeconds,
      detail: detail ?? this.detail,
      modeName: modeName ?? this.modeName,
      modeParameters: modeParameters ?? this.modeParameters,
      lastPushCommandId: lastPushCommandId ?? this.lastPushCommandId,
      lastPushSummary: lastPushSummary ?? this.lastPushSummary,
    );
  }
}

class SessionStatus {
  final SessionTransportMode mode;
  final bool scanning;
  final SessionDevice? connectedDevice;
  final DeviceProfile? connectedProfile;
  final HandshakeStage handshakeStage;
  final int handshakeVerifyMode;
  final int? handshakeVerifyCode;
  final bool protocolReady;
  final bool sleeping;
  final bool bluetoothEnabled;
  final bool wakeAdvertisingSupported;
  final int controllerDeviceId;
  final String? controllerMacAddress;
  final String? latestError;
  final String? latestVersion;
  final bool gpsPushActive;
  final bool gpsAutoPushEnabled;
  final int gpsAutoPushHz;
  final int gpsLocationRequestHz;
  final String? lastVersionResult;
  final String? lastSubscribeResult;
  final String? lastModeSwitchResult;
  final String? lastRecordResult;
  final String? lastSleepResult;
  final String? lastWakeResult;
  final String? lastGpsResult;
  final String? lastKeyReportResult;
  final String? lastRebootResult;
  final bool gpsSignalLocked;
  final String? lastGpsCoordinate;
  final double? lastGpsAltitudeMeters;
  final double? lastGpsSpeedMps;
  final double? lastGpsBearingDegrees;
  final double? lastGpsAccuracyMeters;
  final String? lastGpsProvider;
  final String? lastGpsSource;
  final int? lastGpsSentAtMs;

  const SessionStatus({
    this.mode = SessionTransportMode.real,
    this.scanning = false,
    this.connectedDevice,
    this.connectedProfile,
    this.handshakeStage = HandshakeStage.idle,
    this.handshakeVerifyMode = 1,
    this.handshakeVerifyCode,
    this.protocolReady = false,
    this.sleeping = false,
    this.bluetoothEnabled = true,
    this.wakeAdvertisingSupported = false,
    this.controllerDeviceId = 0x12345678,
    this.controllerMacAddress,
    this.latestError,
    this.latestVersion,
    this.gpsPushActive = false,
    this.gpsAutoPushEnabled = true,
    this.gpsAutoPushHz = 10,
    this.gpsLocationRequestHz = 1,
    this.lastVersionResult,
    this.lastSubscribeResult,
    this.lastModeSwitchResult,
    this.lastRecordResult,
    this.lastSleepResult,
    this.lastWakeResult,
    this.lastGpsResult,
    this.lastKeyReportResult,
    this.lastRebootResult,
    this.gpsSignalLocked = false,
    this.lastGpsCoordinate,
    this.lastGpsAltitudeMeters,
    this.lastGpsSpeedMps,
    this.lastGpsBearingDegrees,
    this.lastGpsAccuracyMeters,
    this.lastGpsProvider,
    this.lastGpsSource,
    this.lastGpsSentAtMs,
  });

  SessionStatus copyWith({
    SessionTransportMode? mode,
    bool? scanning,
    SessionDevice? Function()? connectedDevice,
    DeviceProfile? Function()? connectedProfile,
    HandshakeStage? handshakeStage,
    int? handshakeVerifyMode,
    int? Function()? handshakeVerifyCode,
    bool? protocolReady,
    bool? sleeping,
    bool? bluetoothEnabled,
    bool? wakeAdvertisingSupported,
    int? controllerDeviceId,
    String? Function()? controllerMacAddress,
    String? Function()? latestError,
    String? Function()? latestVersion,
    bool? gpsPushActive,
    bool? gpsAutoPushEnabled,
    int? gpsAutoPushHz,
    int? gpsLocationRequestHz,
    String? Function()? lastVersionResult,
    String? Function()? lastSubscribeResult,
    String? Function()? lastModeSwitchResult,
    String? Function()? lastRecordResult,
    String? Function()? lastSleepResult,
    String? Function()? lastWakeResult,
    String? Function()? lastGpsResult,
    String? Function()? lastKeyReportResult,
    String? Function()? lastRebootResult,
    bool? gpsSignalLocked,
    String? Function()? lastGpsCoordinate,
    double? Function()? lastGpsAltitudeMeters,
    double? Function()? lastGpsSpeedMps,
    double? Function()? lastGpsBearingDegrees,
    double? Function()? lastGpsAccuracyMeters,
    String? Function()? lastGpsProvider,
    String? Function()? lastGpsSource,
    int? Function()? lastGpsSentAtMs,
  }) {
    return SessionStatus(
      mode: mode ?? this.mode,
      scanning: scanning ?? this.scanning,
      connectedDevice: connectedDevice != null ? connectedDevice() : this.connectedDevice,
      connectedProfile: connectedProfile != null ? connectedProfile() : this.connectedProfile,
      handshakeStage: handshakeStage ?? this.handshakeStage,
      handshakeVerifyMode: handshakeVerifyMode ?? this.handshakeVerifyMode,
      handshakeVerifyCode: handshakeVerifyCode != null ? handshakeVerifyCode() : this.handshakeVerifyCode,
      protocolReady: protocolReady ?? this.protocolReady,
      sleeping: sleeping ?? this.sleeping,
      bluetoothEnabled: bluetoothEnabled ?? this.bluetoothEnabled,
      wakeAdvertisingSupported: wakeAdvertisingSupported ?? this.wakeAdvertisingSupported,
      controllerDeviceId: controllerDeviceId ?? this.controllerDeviceId,
      controllerMacAddress: controllerMacAddress != null ? controllerMacAddress() : this.controllerMacAddress,
      latestError: latestError != null ? latestError() : this.latestError,
      latestVersion: latestVersion != null ? latestVersion() : this.latestVersion,
      gpsPushActive: gpsPushActive ?? this.gpsPushActive,
      gpsAutoPushEnabled: gpsAutoPushEnabled ?? this.gpsAutoPushEnabled,
      gpsAutoPushHz: gpsAutoPushHz ?? this.gpsAutoPushHz,
      gpsLocationRequestHz: gpsLocationRequestHz ?? this.gpsLocationRequestHz,
      lastVersionResult: lastVersionResult != null ? lastVersionResult() : this.lastVersionResult,
      lastSubscribeResult: lastSubscribeResult != null ? lastSubscribeResult() : this.lastSubscribeResult,
      lastModeSwitchResult: lastModeSwitchResult != null ? lastModeSwitchResult() : this.lastModeSwitchResult,
      lastRecordResult: lastRecordResult != null ? lastRecordResult() : this.lastRecordResult,
      lastSleepResult: lastSleepResult != null ? lastSleepResult() : this.lastSleepResult,
      lastWakeResult: lastWakeResult != null ? lastWakeResult() : this.lastWakeResult,
      lastGpsResult: lastGpsResult != null ? lastGpsResult() : this.lastGpsResult,
      lastKeyReportResult: lastKeyReportResult != null ? lastKeyReportResult() : this.lastKeyReportResult,
      lastRebootResult: lastRebootResult != null ? lastRebootResult() : this.lastRebootResult,
      gpsSignalLocked: gpsSignalLocked ?? this.gpsSignalLocked,
      lastGpsCoordinate: lastGpsCoordinate != null ? lastGpsCoordinate() : this.lastGpsCoordinate,
      lastGpsAltitudeMeters: lastGpsAltitudeMeters != null ? lastGpsAltitudeMeters() : this.lastGpsAltitudeMeters,
      lastGpsSpeedMps: lastGpsSpeedMps != null ? lastGpsSpeedMps() : this.lastGpsSpeedMps,
      lastGpsBearingDegrees: lastGpsBearingDegrees != null ? lastGpsBearingDegrees() : this.lastGpsBearingDegrees,
      lastGpsAccuracyMeters: lastGpsAccuracyMeters != null ? lastGpsAccuracyMeters() : this.lastGpsAccuracyMeters,
      lastGpsProvider: lastGpsProvider != null ? lastGpsProvider() : this.lastGpsProvider,
      lastGpsSource: lastGpsSource != null ? lastGpsSource() : this.lastGpsSource,
      lastGpsSentAtMs: lastGpsSentAtMs != null ? lastGpsSentAtMs() : this.lastGpsSentAtMs,
    );
  }
}

class SessionLogEntry {
  final LogCategory category;
  final String message;
  final DateTime timestamp;

  SessionLogEntry({
    required this.category,
    required this.message,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();
}
