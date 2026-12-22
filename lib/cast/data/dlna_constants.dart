/// HTTP header names and values defined by the DLNA specification for
/// UPnP/DLNA MediaRenderers.
abstract final class DlnaHeaders {
  static const transferMode = 'transferMode.dlna.org';
  static const contentFeatures = 'contentFeatures.dlna.org';

  static const transferModeStreaming = 'Streaming';
  static const transferModeInteractive = 'Interactive';

  static const contentFeaturesLive =
      'DLNA.ORG_OP=00;DLNA.ORG_CI=0;DLNA.ORG_FLAGS=01700000000000000000000000000000';
  static const contentFeaturesSeekable =
      'DLNA.ORG_OP=01;DLNA.ORG_CI=0;DLNA.ORG_FLAGS=01700000000000000000000000000000';

  static String contentFeaturesFor({required bool isLiveStream}) =>
      isLiveStream ? contentFeaturesLive : contentFeaturesSeekable;
}

/// HTTP header names and values used by Shoutcast/Icecast (ICY) radio streams.
abstract final class IcyHeaders {
  static const requestMetaData = 'Icy-MetaData';
  static const requestMetaDataEnabled = '1';

  static const metaInt = 'icy-metaint';
  static const br = 'icy-br';
  static const genre = 'icy-genre';
  static const name = 'icy-name';
  static const url = 'icy-url';
  static const audioInfo = 'ice-audio-info';
  static const pub = 'icy-pub';
  static const description = 'icy-description';
}
