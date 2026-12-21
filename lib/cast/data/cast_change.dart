import 'cast_device.dart';

sealed class CastChange {
  const CastChange();
}

final class CastDevicesChange extends CastChange {
  const CastDevicesChange(this.devices);

  final List<CastDevice> devices;
}

final class CastActiveDeviceChange extends CastChange {
  const CastActiveDeviceChange(this.device);

  final CastDevice? device;
}

final class CastDiscoveringChange extends CastChange {
  const CastDiscoveringChange(this.isDiscovering);

  final bool isDiscovering;
}

final class CastTransportStateChange extends CastChange {
  const CastTransportStateChange({
    required this.isPlaying,
    this.position,
    this.duration,
    this.completed = false,
  });

  final bool isPlaying;
  final Duration? position;
  final Duration? duration;
  final bool completed;
}

final class CastVolumeChange extends CastChange {
  const CastVolumeChange(this.volume);

  final double volume;
}

final class CastErrorChange extends CastChange {
  const CastErrorChange(this.message);

  final String message;
}
