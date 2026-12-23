import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:musicpod/app/app_router.dart';
import 'package:musicpod/app/page_ids.dart';
import 'package:musicpod/dependencies.dart';
import 'package:musicpod/podcasts/data/podcast_genre.dart';
import 'package:musicpod/search/view/search_section_results_page.dart';
import 'package:musicpod/settings/data/shared_preferences_keys.dart';
import 'package:musicpod/settings/service/settings_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

GoRouter _createTestRouter({required String initialLocation}) {
  final rootKey = GlobalKey<NavigatorState>(debugLabel: 'testRoot');
  final shellKey = GlobalKey<NavigatorState>(debugLabel: 'testShell');
  return GoRouter(
    navigatorKey: rootKey,
    initialLocation: initialLocation,
    routes: [
      ShellRoute(
        navigatorKey: shellKey,
        builder: (context, state, child) => Scaffold(body: child),
        routes: [
          GoRoute(
            path: AppRoutes.discover,
            pageBuilder: (context, state) => const NoTransitionPage(
              key: ValueKey(PageIDs.discover),
              child: Text('Discover Page'),
            ),
          ),
          GoRoute(
            path: AppRoutes.radio,
            pageBuilder: (context, state) => const NoTransitionPage(
              key: ValueKey(PageIDs.radio),
              child: Text('Radio Page'),
            ),
          ),
          GoRoute(
            path: AppRoutes.stationPath,
            pageBuilder: (context, state) => MaterialPage<void>(
              key: state.pageKey,
              maintainState: false,
              child: Text('Station ${state.uri.queryParameters['uuid']}'),
            ),
          ),
          GoRoute(
            path: AppRoutes.podcastPath,
            pageBuilder: (context, state) => MaterialPage<void>(
              key: state.pageKey,
              maintainState: false,
              child: Text('Podcast ${state.uri.queryParameters['feedUrl']}'),
            ),
          ),
        ],
      ),
    ],
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late SettingsService settingsService;

  setUp(() async {
    await GetIt.I.reset();
    SharedPreferences.setMockInitialValues({});
    final sp = await SharedPreferences.getInstance();
    settingsService = SettingsService(sharedPreferences: sp);
    di.registerSingleton<SettingsService>(settingsService);
  });

  test(
    'initial page defaults to discover and restores permanent page',
    () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      expect(container.read(currentPageIdProvider), equals(PageIDs.discover));

      await settingsService.setValue(SPKeys.selectedPage, PageIDs.radio);
      final restoredContainer = ProviderContainer();
      addTearDown(restoredContainer.dispose);
      expect(
        restoredContainer.read(currentPageIdProvider),
        equals(PageIDs.radio),
      );
    },
  );

  test(
    'AppRoutes and pageIdForLocation round-trip special characters safely',
    () {
      expect(
        pageIdForLocation(Uri.parse(AppRoutes.artist('AC/DC'))),
        equals('AC/DC'),
      );
      expect(
        pageIdForLocation(Uri.parse(AppRoutes.genre('Rock/Pop & Indie'))),
        equals('Rock/Pop & Indie'),
      );
      const feedUrl = 'https://example.com/feed.xml?token=abc&v=2';
      expect(
        pageIdForLocation(Uri.parse(AppRoutes.podcast(feedUrl, genre: 'Tech'))),
        equals(feedUrl),
      );
      final searchLocation = AppRoutes.searchSection(
        query: 'the warning',
        section: SearchResultsSection.podcasts,
      );
      expect(
        pageIdForLocation(Uri.parse(searchLocation)),
        equals(searchLocation),
      );
      final chartsLocation = AppRoutes.podcastCharts(PodcastGenre.technology);
      expect(
        pageIdForLocation(Uri.parse(chartsLocation)),
        equals(chartsLocation),
      );
    },
  );

  testWidgets(
    'declarative pushUnique, popOrRoot, and Android system back work cleanly',
    (tester) async {
      final testRouter = _createTestRouter(initialLocation: AppRoutes.discover);
      addTearDown(testRouter.dispose);

      final container = ProviderContainer(
        overrides: [routerProvider.overrideWithValue(testRouter)],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp.router(routerConfig: testRouter),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Discover Page'), findsOneWidget);
      expect(testRouter.canPopOrRoot, isFalse);

      // 1. Push station detail route
      testRouter.pushUnique(AppRoutes.station('station-uuid-1'));
      await tester.pumpAndSettle();
      expect(find.text('Station station-uuid-1'), findsOneWidget);
      expect(testRouter.canPopOrRoot, isTrue);
      expect(container.read(currentPageIdProvider), equals('station-uuid-1'));

      // 2. Simulate Android System Back button
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Discover Page'), findsOneWidget);
      expect(testRouter.canPopOrRoot, isFalse);
      expect(container.read(currentPageIdProvider), equals(PageIDs.discover));

      // 3. Push again and pop via popOrRoot()
      testRouter.pushUnique(AppRoutes.station('station-uuid-1'));
      await tester.pumpAndSettle();
      expect(find.text('Station station-uuid-1'), findsOneWidget);

      testRouter.popOrRoot();
      await tester.pumpAndSettle();
      expect(find.text('Discover Page'), findsOneWidget);
    },
  );

  testWidgets('go replaces pushed detail stack and updates currentPageId', (
    tester,
  ) async {
    final testRouter = _createTestRouter(initialLocation: AppRoutes.discover);
    addTearDown(testRouter.dispose);

    final container = ProviderContainer(
      overrides: [routerProvider.overrideWithValue(testRouter)],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(routerConfig: testRouter),
      ),
    );
    await tester.pumpAndSettle();

    testRouter.pushUnique(AppRoutes.podcast('https://example.com/podcast.xml'));
    await tester.pumpAndSettle();
    expect(
      find.text('Podcast https://example.com/podcast.xml'),
      findsOneWidget,
    );
    expect(testRouter.canPopOrRoot, isTrue);

    testRouter.go(AppRoutes.radio);
    await tester.pumpAndSettle();
    expect(find.text('Radio Page'), findsOneWidget);
    expect(testRouter.canPopOrRoot, isFalse);
    expect(container.read(currentPageIdProvider), equals(PageIDs.radio));
  });

  test('transient route paths reset to discover on startup', () async {
    await settingsService.setValue(
      SPKeys.selectedPage,
      AppRoutes.search('the warning'),
    );
    final freshContainer = ProviderContainer();
    addTearDown(freshContainer.dispose);
    expect(
      freshContainer.read(currentPageIdProvider),
      equals(PageIDs.discover),
    );
  });

  testWidgets(
    'pushed detail routes (e.g. unsubscribed podcast) are not persisted as startup page',
    (tester) async {
      await settingsService.setValue(SPKeys.selectedPage, PageIDs.discover);
      final testRouter = _createTestRouter(initialLocation: AppRoutes.discover);
      addTearDown(testRouter.dispose);

      final container = ProviderContainer(
        overrides: [routerProvider.overrideWithValue(testRouter)],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp.router(routerConfig: testRouter),
        ),
      );
      await tester.pumpAndSettle();

      const unsubscribedFeedUrl = 'https://example.com/unsubscribed.xml';
      testRouter.pushUnique(AppRoutes.podcast(unsubscribedFeedUrl));
      await tester.pumpAndSettle();

      expect(find.text('Podcast $unsubscribedFeedUrl'), findsOneWidget);
      expect(
        settingsService.getString(SPKeys.selectedPage),
        equals(PageIDs.discover),
      );
    },
  );
}
