class PageIDs {
  static const discover = 'discover';
  static const settings = 'settings';
  static const localAudio = 'localAudio';
  static const podcasts = 'podcasts';
  static const radio = 'radio';
  static const customContent = 'newCustomContent';
  static const likedAudios = 'likedAudios';

  // Legacy & transient route IDs (never persisted as startup page)
  static const legacySearch = 'searchPageId';
  static const radioDiscover = 'radio-discover';
  static const radioAllTags = 'radio-all-tags';

  static const _searchPrefix = 'search:';
  static const _searchLocalPrefix = 'search-local:';
  static const _searchPodcastsPrefix = 'search-podcasts:';
  static const _searchRadioPrefix = 'search-radio:';
  static const _podcastChartsPrefix = 'podcast-charts:';
  static const _radioTagPrefix = 'radio-tag:';

  static String search(String query) => '$_searchPrefix${query.toLowerCase()}';
  static String searchLocal(String query) =>
      '$_searchLocalPrefix${query.toLowerCase()}';
  static String searchPodcasts(String query) =>
      '$_searchPodcastsPrefix${query.toLowerCase()}';
  static String searchRadio(String query) =>
      '$_searchRadioPrefix${query.toLowerCase()}';
  static String podcastCharts(String genreId) =>
      '$_podcastChartsPrefix$genreId';
  static String radioTag(String tag) => '$_radioTagPrefix${tag.toLowerCase()}';

  static const _transientExact = {legacySearch, radioDiscover, radioAllTags};

  static const _transientPrefixes = [
    _searchPrefix,
    _searchLocalPrefix,
    _searchPodcastsPrefix,
    _searchRadioPrefix,
    _podcastChartsPrefix,
    _radioTagPrefix,
  ];

  static bool isRestorable(String pageId) =>
      !_transientExact.contains(pageId) &&
      !_transientPrefixes.any(pageId.startsWith);

  static const permanent = {
    discover,
    likedAudios,
    localAudio,
    podcasts,
    radio,
    settings,
    customContent,
  };
}
