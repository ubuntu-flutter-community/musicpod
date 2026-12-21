import 'package:injectable/injectable.dart';
import 'package:upnp_client/upnp_client.dart';

@module
abstract class UpnpModule {
  @lazySingleton
  DeviceDiscoverer get deviceDiscoverer => DeviceDiscoverer();
}
