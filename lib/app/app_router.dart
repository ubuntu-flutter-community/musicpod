import 'dart:async';

import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../custom_content/view/custom_content_page.dart';
import '../dependencies.dart';
import '../discover/view/discover_page.dart';
import '../discover/view/podcast_genre_charts_page.dart';
import '../discover/view/radio_all_tags_page.dart';
import '../discover/view/radio_discover_stations_page.dart';
import '../extensions/platform_x.dart';
import '../local_audio/view/album_page.dart';
import '../local_audio/view/artist_page.dart';
import '../local_audio/view/genre_page.dart';
import '../local_audio/view/liked_audio_page.dart';
import '../local_audio/view/local_audio_page.dart';
import '../local_audio/view/playlist_page.dart';
import '../podcasts/data/podcast_genre.dart';
import '../podcasts/view/podcast_page.dart';
import '../podcasts/view/podcasts_page.dart';
import '../radio/view/radio_page.dart';
import '../radio/view/radio_tag_page.dart';
import '../radio/view/station_page.dart';
import '../search/view/search_results_page.dart';
import '../search/view/search_section_results_page.dart';
import '../settings/data/shared_preferences_keys.dart';
import '../settings/service/settings_service.dart';
import '../settings/view/settings_page.dart';
import 'page_ids.dart';
import 'view/master_detail_shell.dart';

part 'app_router.g.dart';

@Riverpod(keepAlive: true)
GoRouter router(Ref ref) {
  final settingsService = di<SettingsService>();
  final saved = settingsService.getString(SPKeys.selectedPage);
  final initialPageId = (saved != null && PageIDs.permanent.contains(saved))
      ? saved
      : PageIDs.discover;

  final goRouter = createAppRouter(
    initialLocation: _locationForPageId(initialPageId),
  );

  var lastPersisted = initialPageId;
  void onRouteChanged() {
    final config = goRouter.routerDelegate.currentConfiguration;
    if (config.isEmpty) return;
    final pageId = pageIdForLocation(config.uri);
    if (PageIDs.permanent.contains(pageId) && pageId != lastPersisted) {
      lastPersisted = pageId;
      unawaited(settingsService.setValue(SPKeys.selectedPage, pageId));
    }
  }

  goRouter.routerDelegate.addListener(onRouteChanged);
  ref.onDispose(() {
    goRouter.routerDelegate.removeListener(onRouteChanged);
    goRouter.dispose();
  });

  return goRouter;
}

@Riverpod(keepAlive: true)
class CurrentPageId extends _$CurrentPageId {
  @override
  String build() {
    final goRouter = ref.watch(routerProvider);
    void onRouteChanged() {
      final next = pageIdForLocation(goRouter.currentUri);
      if (next == state) return;
      Future<void>.microtask(() {
        if (ref.mounted && state != next) {
          state = next;
        }
      });
    }

    goRouter.routerDelegate.addListener(onRouteChanged);
    ref.onDispose(() => goRouter.routerDelegate.removeListener(onRouteChanged));

    return pageIdForLocation(goRouter.currentUri);
  }
}

extension AppRouterX on GoRouter {
  Uri get currentUri {
    final config = routerDelegate.currentConfiguration;
    if (config.isNotEmpty) {
      final last = config.last;
      if (last is ImperativeRouteMatch) {
        return last.matches.uri;
      }
      return config.uri;
    }
    return routeInformationProvider.value.uri;
  }

  String get currentLocation => currentUri.toString();

  void pushUnique(String location, {bool replace = false}) {
    if (location == currentLocation) return;
    if (replace) {
      unawaited(pushReplacement(location));
    } else {
      unawaited(push(location));
    }
  }

  bool get canPopOrRoot =>
      canPop() || (rootNavigatorKey.currentState?.canPop() == true);

  void popOrRoot() {
    if (canPop()) {
      pop();
    } else if (rootNavigatorKey.currentState?.canPop() == true) {
      rootNavigatorKey.currentState?.maybePop();
    }
  }
}

final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>(
  debugLabel: 'rootNavigatorKey',
);
final GlobalKey<NavigatorState> shellNavigatorKey = GlobalKey<NavigatorState>(
  debugLabel: 'shellNavigatorKey',
);

abstract final class AppRoutes {
  static const discover = '/discover';
  static const localAudio = '/localAudio';
  static const radio = '/radio';
  static const podcasts = '/podcasts';
  static const likedAudios = '/likedAudios';
  static const settings = '/settings';
  static const customContent = '/customContent';

  static const albumPath = '/album';
  static const artistPath = '/artist';
  static const genrePath = '/genre';
  static const playlistPath = '/playlist';
  static const stationPath = '/station';
  static const podcastPath = '/podcast';
  static const searchPath = '/search';
  static const searchSectionPath = '/search-section';
  static const podcastChartsPath = '/podcast-charts';
  static const radioDiscover = '/radio-discover';
  static const radioTags = '/radio-tags';
  static const radioTagPath = '/radio-tag';

  static String album(int id) =>
      Uri(path: albumPath, queryParameters: {'id': id.toString()}).toString();

  static String artist(String name) =>
      Uri(path: artistPath, queryParameters: {'name': name}).toString();

  static String genre(String name) =>
      Uri(path: genrePath, queryParameters: {'name': name}).toString();

  static String playlist(String id) =>
      Uri(path: playlistPath, queryParameters: {'id': id}).toString();

  static String station(String uuid) =>
      Uri(path: stationPath, queryParameters: {'uuid': uuid}).toString();

  static String podcast(String feedUrl, {String? genre}) => Uri(
    path: podcastPath,
    queryParameters: {'feedUrl': feedUrl, if (genre != null) 'genre': genre},
  ).toString();

  static String search(String query) =>
      Uri(path: searchPath, queryParameters: {'q': query}).toString();

  static String searchSection({
    required String query,
    required SearchResultsSection section,
  }) => Uri(
    path: searchSectionPath,
    queryParameters: {'section': section.name, 'q': query},
  ).toString();

  static String podcastCharts(PodcastGenre genre) => Uri(
    path: podcastChartsPath,
    queryParameters: {'genre': genre.name},
  ).toString();

  static String radioTag(String tag) =>
      Uri(path: radioTagPath, queryParameters: {'tag': tag}).toString();
}

String _locationForPageId(String pageId) => switch (pageId) {
  PageIDs.discover => AppRoutes.discover,
  PageIDs.localAudio => AppRoutes.localAudio,
  PageIDs.radio => AppRoutes.radio,
  PageIDs.podcasts => AppRoutes.podcasts,
  PageIDs.likedAudios => AppRoutes.likedAudios,
  PageIDs.settings => AppRoutes.settings,
  PageIDs.customContent => AppRoutes.customContent,
  _ => AppRoutes.discover,
};

String pageIdForLocation(Uri uri) => switch (uri.path) {
  AppRoutes.discover => PageIDs.discover,
  AppRoutes.localAudio => PageIDs.localAudio,
  AppRoutes.radio => PageIDs.radio,
  AppRoutes.podcasts => PageIDs.podcasts,
  AppRoutes.likedAudios => PageIDs.likedAudios,
  AppRoutes.settings => PageIDs.settings,
  AppRoutes.customContent => PageIDs.customContent,
  AppRoutes.albumPath => uri.queryParameters['id'] ?? PageIDs.localAudio,
  AppRoutes.artistPath => uri.queryParameters['name'] ?? PageIDs.localAudio,
  AppRoutes.genrePath => uri.queryParameters['name'] ?? PageIDs.localAudio,
  AppRoutes.playlistPath => uri.queryParameters['id'] ?? PageIDs.localAudio,
  AppRoutes.stationPath => uri.queryParameters['uuid'] ?? PageIDs.radio,
  AppRoutes.podcastPath => uri.queryParameters['feedUrl'] ?? PageIDs.podcasts,
  _ => uri.toString(),
};

Page<void> _detailPage(GoRouterState state, Widget child) {
  if (isMobile) {
    return MaterialPage<void>(
      key: state.pageKey,
      maintainState: false,
      child: child,
    );
  }
  return CustomTransitionPage<void>(
    key: state.pageKey,
    maintainState: false,
    transitionDuration: Duration.zero,
    reverseTransitionDuration: Duration.zero,
    transitionsBuilder: (_, _, _, child) => child,
    child: child,
  );
}

GoRouter createAppRouter({
  required String initialLocation,
  List<NavigatorObserver>? observers,
}) => GoRouter(
  navigatorKey: rootNavigatorKey,
  initialLocation: initialLocation,
  observers: observers,
  routes: [
    ShellRoute(
      navigatorKey: shellNavigatorKey,
      observers: observers,
      builder: (context, state, child) => MasterDetailShell(child: child),
      routes: [
        GoRoute(path: '/', redirect: (_, _) => initialLocation),
        GoRoute(
          path: AppRoutes.discover,
          pageBuilder: (context, state) => const NoTransitionPage(
            key: ValueKey(PageIDs.discover),
            child: DiscoverPage(),
          ),
        ),
        GoRoute(
          path: AppRoutes.localAudio,
          pageBuilder: (context, state) => const NoTransitionPage(
            key: ValueKey(PageIDs.localAudio),
            child: LocalAudioPage(),
          ),
        ),
        GoRoute(
          path: AppRoutes.radio,
          pageBuilder: (context, state) => const NoTransitionPage(
            key: ValueKey(PageIDs.radio),
            child: RadioPage(),
          ),
        ),
        GoRoute(
          path: AppRoutes.podcasts,
          pageBuilder: (context, state) => const NoTransitionPage(
            key: ValueKey(PageIDs.podcasts),
            child: PodcastsPage(),
          ),
        ),
        GoRoute(
          path: AppRoutes.likedAudios,
          pageBuilder: (context, state) => const NoTransitionPage(
            key: ValueKey(PageIDs.likedAudios),
            child: LikedAudioPage(),
          ),
        ),
        GoRoute(
          path: AppRoutes.settings,
          pageBuilder: (context, state) => const NoTransitionPage(
            key: ValueKey(PageIDs.settings),
            child: SettingsPage(),
          ),
        ),
        GoRoute(
          path: AppRoutes.customContent,
          pageBuilder: (context, state) => const NoTransitionPage(
            key: ValueKey(PageIDs.customContent),
            child: CustomContentPage(),
          ),
        ),
        GoRoute(
          path: AppRoutes.albumPath,
          pageBuilder: (context, state) {
            final id = int.tryParse(state.uri.queryParameters['id'] ?? '');
            if (id == null) {
              return _detailPage(state, const LocalAudioPage());
            }
            return _detailPage(state, AlbumPage(id: id));
          },
        ),
        GoRoute(
          path: AppRoutes.artistPath,
          pageBuilder: (context, state) {
            final name = state.uri.queryParameters['name'] ?? '';
            return _detailPage(state, ArtistPage(pageId: name));
          },
        ),
        GoRoute(
          path: AppRoutes.genrePath,
          pageBuilder: (context, state) {
            final genre = state.uri.queryParameters['name'] ?? '';
            return _detailPage(state, GenrePage(genre: genre));
          },
        ),
        GoRoute(
          path: AppRoutes.playlistPath,
          pageBuilder: (context, state) {
            final id = state.uri.queryParameters['id'] ?? '';
            return _detailPage(state, PlaylistPage(pageId: id));
          },
        ),
        GoRoute(
          path: AppRoutes.stationPath,
          pageBuilder: (context, state) {
            final uuid = state.uri.queryParameters['uuid'] ?? '';
            return _detailPage(state, StationPage(uuid: uuid));
          },
        ),
        GoRoute(
          path: AppRoutes.podcastPath,
          pageBuilder: (context, state) {
            final feedUrl = state.uri.queryParameters['feedUrl'] ?? '';
            final genre = state.uri.queryParameters['genre'];
            return _detailPage(
              state,
              PodcastPage(feedUrl: feedUrl, genre: genre),
            );
          },
        ),
        GoRoute(
          path: AppRoutes.searchPath,
          redirect: (context, state) => state.uri.queryParameters['q'] == null
              ? AppRoutes.discover
              : null,
          pageBuilder: (context, state) {
            final query = state.uri.queryParameters['q'] ?? '';
            return _detailPage(state, SearchResultsPage(query: query));
          },
        ),
        GoRoute(
          path: AppRoutes.searchSectionPath,
          pageBuilder: (context, state) {
            final query = state.uri.queryParameters['q'] ?? '';
            final sectionName = state.uri.queryParameters['section'];
            final section =
                SearchResultsSection.values.firstWhereOrNull(
                  (s) => s.name == sectionName,
                ) ??
                SearchResultsSection.local;
            return _detailPage(
              state,
              SearchSectionResultsPage(query: query, section: section),
            );
          },
        ),
        GoRoute(
          path: AppRoutes.podcastChartsPath,
          pageBuilder: (context, state) {
            final genreParam = state.uri.queryParameters['genre'] ?? '';
            final genre =
                PodcastGenre.values.firstWhereOrNull(
                  (g) => g.name == genreParam,
                ) ??
                PodcastGenre.fromString(genreParam);
            return _detailPage(state, PodcastGenreChartsPage(genre: genre));
          },
        ),
        GoRoute(
          path: AppRoutes.radioDiscover,
          pageBuilder: (context, state) =>
              _detailPage(state, const RadioDiscoverStationsPage()),
        ),
        GoRoute(
          path: AppRoutes.radioTags,
          pageBuilder: (context, state) =>
              _detailPage(state, const RadioAllTagsPage()),
        ),
        GoRoute(
          path: AppRoutes.radioTagPath,
          pageBuilder: (context, state) {
            final tag = state.uri.queryParameters['tag'] ?? '';
            return _detailPage(state, RadioTagPage(tag: tag));
          },
        ),
      ],
    ),
  ],
);
