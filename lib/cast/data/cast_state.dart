import 'cast_device.dart';

class CastState {
  const CastState({
    this.devices = const [],
    this.activeDevice,
    this.isDiscovering = false,
    this.errorMessage,
  });

  final List<CastDevice> devices;
  final CastDevice? activeDevice;
  final bool isDiscovering;
  final String? errorMessage;

  bool get isCasting => activeDevice != null;

  CastState copyWith({
    List<CastDevice>? devices,
    CastDevice? activeDevice,
    bool clearActiveDevice = false,
    bool? isDiscovering,
    String? errorMessage,
    bool clearErrorMessage = false,
  }) {
    return CastState(
      devices: devices ?? this.devices,
      activeDevice: clearActiveDevice
          ? null
          : (activeDevice ?? this.activeDevice),
      isDiscovering: isDiscovering ?? this.isDiscovering,
      errorMessage: clearErrorMessage
          ? null
          : (errorMessage ?? this.errorMessage),
    );
  }
}
