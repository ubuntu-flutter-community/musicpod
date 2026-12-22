import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../dependencies.dart';
import '../../player/service/player_service.dart';
import '../data/cast_change.dart';
import '../data/cast_device.dart';
import '../data/cast_state.dart';
import '../service/cast_service.dart';

part 'cast_manager.g.dart';

@Riverpod(keepAlive: true)
class CastManager extends _$CastManager {
  late final CastService _castService = di<CastService>();
  late final PlayerService _playerService = di<PlayerService>();

  @override
  CastState build() {
    final sub = _castService.changes.listen((change) {
      switch (change) {
        case CastDevicesChange(:final devices):
          state = state.copyWith(devices: devices, clearErrorMessage: true);
        case CastActiveDeviceChange(:final device):
          state = state.copyWith(
            activeDevice: device,
            clearActiveDevice: device == null,
            clearErrorMessage: true,
          );
        case CastDiscoveringChange(:final isDiscovering):
          state = state.copyWith(isDiscovering: isDiscovering);
        case CastErrorChange(:final message):
          state = state.copyWith(errorMessage: message);
        case CastTransportStateChange() ||
            CastVolumeChange() ||
            CastIcyMetadataChange():
          break;
      }
    });
    ref.onDispose(sub.cancel);

    return CastState(
      devices: _castService.devices,
      activeDevice: _castService.activeDevice,
      isDiscovering: _castService.isDiscovering,
    );
  }

  Future<void> discoverDevices() => _castService.discoverDevices();

  Future<void> connect(CastDevice device) =>
      _playerService.connectCastDevice(device);

  Future<void> disconnect({bool resumeLocally = false}) =>
      _playerService.disconnectCastDevice(resumeLocally: resumeLocally);
}
