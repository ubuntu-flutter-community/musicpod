import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mockito/mockito.dart';
import 'package:musicpod/common/persistence/database.dart';
import 'package:musicpod/player/service/player_service.dart';
import 'package:musicpod/podcasts/data/podcast_update_capsule.dart';
import 'package:musicpod/podcasts/manager/episodes_manager.dart';
import 'package:musicpod/podcasts/manager/podcast_updated_feeds_manager.dart';
import 'package:musicpod/podcasts/manager/podcast_updates_manager.dart';
import 'package:musicpod/podcasts/persistence/podcast_dao.dart';
import 'package:musicpod/podcasts/service/download_service.dart';
import 'package:musicpod/podcasts/service/podcast_service.dart';
import 'package:musicpod/settings/service/settings_service.dart';

import 'icy_metadata_manager_test.mocks.dart' show MockPlayerService;
import 'podcast_riverpod_managers_test.mocks.dart' show MockDownloadService;
import 'podcast_updates_disposal_test.mocks.dart' show MockSettingsService;

String _buildRssFeed(List<({String title, String url, String pubDate})> items) {
  final itemXml = items
      .map(
        (item) =>
            '''
    <item>
      <title>${item.title}</title>
      <description>Description for ${item.title}</description>
      <pubDate>${item.pubDate}</pubDate>
      <enclosure url="${item.url}" length="12345" type="audio/mpeg" />
    </item>''',
      )
      .join('\n');

  return '''<?xml version="1.0" encoding="UTF-8"?>
<rss version="2.0" xmlns:itunes="http://www.itunes.com/dtds/podcast-1.0.dtd">
  <channel>
    <title>Test Podcast</title>
    <description>Test Podcast Description</description>
    <itunes:image href="https://example.com/cover.png" />
    $itemXml
  </channel>
</rss>''';
}

void main() {
  late Database db;
  late PodcastDao dao;
  late PodcastService podcastService;
  late HttpServer server;
  late String feedUrl;
  late String currentRss;

  setUp(() async {
    await GetIt.I.reset();
    db = Database(NativeDatabase.memory());
    dao = PodcastDao(db: db);

    final mockSettingsService = MockSettingsService();
    when(mockSettingsService.getBool(any)).thenReturn(false);
    when(mockSettingsService.getString(any)).thenReturn(null);
    when(mockSettingsService.getInt(any)).thenReturn(0);

    final mockPlayerService = MockPlayerService();
    when(mockPlayerService.lastPositions).thenReturn(const {});
    when(mockPlayerService.changes).thenAnswer((_) => const Stream.empty());

    final mockDownloadService = MockDownloadService();

    podcastService = PodcastService(
      settingsService: mockSettingsService,
      dao: dao,
    );

    GetIt.I.registerSingleton<SettingsService>(mockSettingsService);
    GetIt.I.registerSingleton<PlayerService>(mockPlayerService);
    GetIt.I.registerSingleton<DownloadService>(mockDownloadService);
    GetIt.I.registerSingleton<PodcastService>(podcastService);

    currentRss = _buildRssFeed([
      (
        title: 'Episode 1',
        url: 'https://example.com/ep1.mp3',
        pubDate: 'Mon, 01 Jan 2026 10:00:00 GMT',
      ),
    ]);

    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    server.listen((request) {
      request.response
        ..statusCode = HttpStatus.ok
        ..headers.contentType = ContentType('application', 'rss+xml')
        ..write(currentRss);
      request.response.close();
    });
    feedUrl = 'http://${server.address.address}:${server.port}/feed.xml';
  });

  tearDown(() async {
    await server.close(force: true);
    await db.close();
    await GetIt.I.reset();
  });

  test(
    'checking for podcast updates saves new episodes to DB and updates EpisodesManager UI state',
    () async {
      // Subscribe and perform initial fetch (1 episode)
      await dao.addPodcast(
        feedUrl: feedUrl,
        subscribe: true,
        imageUrl: 'https://example.com/cover.png',
        name: 'Test Podcast',
        artist: 'Test Artist',
      );

      final container = ProviderContainer();
      addTearDown(container.dispose);

      // Watch EpisodesManager as an open PodcastPage would
      final sub = container.listen(episodesManagerProvider(feedUrl), (_, _) {});
      addTearDown(sub.close);

      final initialEpisodes = await container.read(
        episodesManagerProvider(feedUrl).future,
      );
      expect(initialEpisodes.allEpisodes.map((e) => e.title), ['Episode 1']);
      expect((await dao.getEpisodes(feedUrl)).length, 1);

      // Publish a new episode on the feed
      currentRss = _buildRssFeed([
        (
          title: 'Episode 2',
          url: 'https://example.com/ep2.mp3',
          pubDate: 'Tue, 02 Jan 2026 10:00:00 GMT',
        ),
        (
          title: 'Episode 1',
          url: 'https://example.com/ep1.mp3',
          pubDate: 'Mon, 01 Jan 2026 10:00:00 GMT',
        ),
      ]);

      // Trigger update check via PodcastUpdatesManager
      await container
          .read(podcastUpdatesManagerProvider.notifier)
          .run(
            PodcastUpdateCapsule(
              type: PodcastUpdateType.update,
              feedUrls: [feedUrl],
            ),
          );

      // 1. DB must contain both episodes
      final dbEpisodes = await dao.getEpisodes(feedUrl);
      expect(
        dbEpisodes.map((e) => e.title).toSet(),
        containsAll(['Episode 1', 'Episode 2']),
      );

      // 2. Updated-feeds provider must mark the feed as updated
      final updatedFeeds = await container.read(
        podcastUpdatedFeedsManagerProvider.future,
      );
      expect(updatedFeeds, contains(feedUrl));

      // 3. EpisodesManager UI state must also reflect the new episode
      final refreshedEpisodes = await container.read(
        episodesManagerProvider(feedUrl).future,
      );
      expect(
        refreshedEpisodes.allEpisodes.map((e) => e.title).toSet(),
        containsAll(['Episode 1', 'Episode 2']),
      );
    },
  );
}
