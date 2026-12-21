import 'package:upnp_client/upnp_client.dart';

class CastDevice {
  const CastDevice({
    required this.id,
    required this.name,
    this.modelName,
    this.manufacturer,
    this.locationUrl,
    this.supportsVolume = false,
  });

  factory CastDevice.fromMediaRenderer(MediaRenderer renderer) {
    final description = renderer.description;
    final id =
        description?.uuid ??
        renderer.url ??
        description?.friendlyName ??
        renderer.hashCode.toString();
    final name =
        description?.friendlyName ??
        description?.modelName ??
        renderer.url ??
        id;
    return CastDevice(
      id: id,
      name: name,
      modelName: description?.modelName,
      manufacturer: description?.manufacturer,
      locationUrl: renderer.url,
      supportsVolume: renderer.renderingControl != null,
    );
  }

  final String id;
  final String name;
  final String? modelName;
  final String? manufacturer;
  final String? locationUrl;
  final bool supportsVolume;

  String? get host =>
      locationUrl == null ? null : Uri.tryParse(locationUrl!)?.host;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CastDevice && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => 'CastDevice(id: $id, name: $name, model: $modelName)';
}
