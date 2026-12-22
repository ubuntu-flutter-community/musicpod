import 'package:media_kit/media_kit.dart';

import '../../../common/logging.dart';

Future<void> observeProperty({
  required String property,
  required PlatformPlayer? platform,
  Future<void> Function(String)? listener,
}) async {
  final nativePlayer = platform is NativePlayer ? platform : null;
  if (nativePlayer == null) {
    return Future.value();
  }

  try {
    if (listener == null) {
      if (nativePlayer.observed.containsKey(property)) {
        Logger.i('Unobserving', tag: 'MpvProperty:$property');
        await nativePlayer.unobserveProperty(property);
      }
    } else if (!nativePlayer.observed.containsKey(property)) {
      Logger.i('Observing', tag: 'MpvProperty:$property');
      await nativePlayer.observeProperty(property, listener);
    }
  } catch (e, s) {
    Logger.e(e, trace: s, tag: 'MpvProperty:$property');
  }
}
