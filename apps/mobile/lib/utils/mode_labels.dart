import '../models/session_models.dart';

String modeLabel(CameraFamily family, int mode) {
  if (family == CameraFamily.osmo360) {
    return _osmo360ModeLabel(mode);
  }
  return _actionModeLabel(mode);
}

String _actionModeLabel(int mode) {
  switch (mode) {
    case 0x00:
      return '慢动作';
    case 0x01:
      return '视频';
    case 0x02:
      return '照片';
    case 0x05:
      return '延时';
    case 0x0A:
      return '横竖屏';
    case 0x28:
      return '抓拍';
    case 0x34:
      return '便捷';
    default:
      return '模式 0x${mode.toRadixString(16).padLeft(2, '0').toUpperCase()}';
  }
}

String _osmo360ModeLabel(int mode) {
  switch (mode) {
    case 0x01:
      return '视频';
    case 0x05:
      return '延时';
    case 0x38:
      return '全景';
    case 0x3A:
      return '星轨';
    case 0x3C:
      return '慢动作';
    case 0x3F:
      return '照片';
    case 0x41:
      return '连拍';
    case 0x43:
      return '抓拍';
    case 0x44:
      return '延时拍';
    case 0x4A:
      return '便捷';
    default:
      return '模式 0x${mode.toRadixString(16).padLeft(2, '0').toUpperCase()}';
  }
}
