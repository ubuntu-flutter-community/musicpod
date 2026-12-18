import 'package:flutter/material.dart';
import 'package:musicpod/dependencies.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:musicpod/app/app_router.dart';
import 'package:musicpod/app/page_ids.dart';
import 'package:musicpod/app/routing_manager.dart';
import 'package:musicpod/settings/data/shared_preferences_keys.dart';
import 'package:musicpod/settings/service/settings_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late ProviderContainer container;
  late SettingsService settingsService;

  setUp(() async {
    await GetIt.I.reset();
    SharedPreferences.setMockInitialValues({});
    final sp = await SharedPreferences.getInstance();
    settingsService = SettingsService(sharedPreferences: sp);
    di.registerSingleton<SettingsService>(settingsService);

    container = ProviderContainer();
  });

  tearDown(() {
    container.dispose();
  });

  test(
    'initial state and setSelectedPageId updates state and selectedPageId',
    () async {
      final routingManager = container.read(routingManagerProvider.notifier);
      expect(container.read(routingManagerProvider), equals(PageIDs.discover));
      expect(routingManager.selectedPageId, equals(PageIDs.discover));

      await routingManager.setSelectedPageId(PageIDs.radio);
      expect(container.read(routingManagerProvider), equals(PageIDs.radio));
      expect(routingManager.selectedPageId, equals(PageIDs.radio));
    },
  );

  testWidgets('RoutingManager push and pop updates currentRouteName', (
    tester,
  ) async {
    final routingManager = container.read(routingManagerProvider.notifier);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          navigatorKey: shellNavigatorKey,
          navigatorObservers: [routingManager],
          home: const Scaffold(body: Text('Home')),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Step 1: Push station page
    await routingManager.push(
      pageId: 'station-uuid-1',
      builder: (context) => const Scaffold(body: Text('Station Page')),
    );
    await tester.pumpAndSettle();
    expect(routingManager.currentRouteName, equals('station-uuid-1'));

    // Step 2: Pop back
    routingManager.pop();
    await tester.pumpAndSettle();
    expect(routingManager.currentRouteName, equals(PageIDs.discover));

    // Step 3: Click station page again
    await routingManager.push(
      pageId: 'station-uuid-1',
      builder: (context) => const Scaffold(body: Text('Station Page')),
    );
    await tester.pumpAndSettle();
    expect(routingManager.currentRouteName, equals('station-uuid-1'));
  });

  testWidgets(
    'RoutingManager navigating back to root via push(pageId: discover)',
    (tester) async {
      final routingManager = container.read(routingManagerProvider.notifier);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            navigatorKey: shellNavigatorKey,
            navigatorObservers: [routingManager],
            home: const Scaffold(body: Text('Discover Page')),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // 1. User is on discover page, taps station
      await routingManager.push(
        pageId: 'station-uuid-1',
        builder: (context) => const Scaffold(body: Text('Station Page')),
      );
      await tester.pumpAndSettle();
      expect(routingManager.currentRouteName, equals('station-uuid-1'));

      // 2. User navigates back to discover page by clicking Discover in sidebar
      await routingManager.push(pageId: PageIDs.discover);
      await tester.pumpAndSettle();
      expect(routingManager.currentRouteName, equals(PageIDs.discover));

      await routingManager.push(
        pageId: 'station-uuid-1',
        builder: (context) => const Scaffold(body: Text('Station Page')),
      );
      await tester.pumpAndSettle();
      expect(routingManager.currentRouteName, equals('station-uuid-1'));
    },
  );

  testWidgets('RoutingManager push, pop, and push again', (tester) async {
    final routingManager = container.read(routingManagerProvider.notifier);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          navigatorKey: shellNavigatorKey,
          navigatorObservers: [routingManager],
          home: const Scaffold(body: Text('Discover Page')),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(routingManager.currentRouteName, equals(PageIDs.discover));

    // 1. Push podcast page
    const feedUrl = 'https://example.com/podcast.xml';
    await routingManager.push(
      pageId: feedUrl,
      builder: (context) => const Scaffold(body: Text('Podcast Page')),
    );
    await tester.pumpAndSettle();

    expect(routingManager.currentRouteName, equals(feedUrl));

    // 2. Navigate back
    routingManager.pop();
    await tester.pumpAndSettle();

    expect(routingManager.currentRouteName, equals(PageIDs.discover));

    // 3. Click on podcast_card again
    await routingManager.push(
      pageId: feedUrl,
      builder: (context) => const Scaffold(body: Text('Podcast Page')),
    );
    await tester.pumpAndSettle();

    expect(routingManager.currentRouteName, equals(feedUrl));
  });

  testWidgets(
    'RoutingManager correctly ignores GoRouter route names starting with /',
    (tester) async {
      final routingManager = container.read(routingManagerProvider.notifier);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            navigatorKey: shellNavigatorKey,
            navigatorObservers: [routingManager],
            onGenerateRoute: (settings) {
              return MaterialPageRoute(
                settings: const RouteSettings(name: '/discover'),
                builder: (context) =>
                    const Scaffold(body: Text('Discover Page')),
              );
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      // The base route '/discover' should NOT be treated as a top route
      expect(routingManager.currentRouteName, equals(PageIDs.discover));

      // Push detail route
      const feedUrl = 'https://example.com/podcast.xml';
      await routingManager.push(
        pageId: feedUrl,
        builder: (context) => const Scaffold(body: Text('Podcast Page')),
      );
      await tester.pumpAndSettle();
      expect(routingManager.currentRouteName, equals(feedUrl));

      // Pop back to /discover: previousRoute is '/discover'
      routingManager.pop();
      await tester.pumpAndSettle();

      // _topRouteName must be null because prevName '/discover' starts with '/'
      expect(routingManager.currentRouteName, equals(PageIDs.discover));

      // Click on podcast again: must push successfully
      await routingManager.push(
        pageId: feedUrl,
        builder: (context) => const Scaffold(body: Text('Podcast Page')),
      );
      await tester.pumpAndSettle();
      expect(routingManager.currentRouteName, equals(feedUrl));
    },
  );

  test(
    'transient search and discover detail routes are not persisted and reset to discover on startup',
    () async {
      final routingManager = container.read(routingManagerProvider.notifier);

      final searchPageId = PageIDs.search('the warning');
      await routingManager.setSelectedPageId(PageIDs.localAudio);
      await routingManager.setSelectedPageId(searchPageId);
      expect(
        settingsService.getString(SPKeys.selectedPage),
        equals(PageIDs.localAudio),
      );
      expect(routingManager.selectedPageId, equals(searchPageId));

      // Simulate restarting with a legacy persisted transient search pageId
      await settingsService.setValue(SPKeys.selectedPage, searchPageId);
      final freshContainer = ProviderContainer();
      addTearDown(freshContainer.dispose);
      final freshManager = freshContainer.read(routingManagerProvider.notifier);
      expect(freshManager.selectedPageId, equals(PageIDs.discover));
      expect(freshManager.currentRouteName, equals(PageIDs.discover));
    },
  );

  testWidgets(
    'imperatively pushed detail routes (e.g. unsubscribed podcast) are not persisted as startup page',
    (tester) async {
      final routingManager = container.read(routingManagerProvider.notifier);
      await routingManager.setSelectedPageId(PageIDs.discover);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            navigatorKey: shellNavigatorKey,
            navigatorObservers: [routingManager],
            home: const Scaffold(body: Text('Discover Page')),
          ),
        ),
      );
      await tester.pumpAndSettle();

      const unsubscribedFeedUrl = 'https://example.com/unsubscribed.xml';
      await routingManager.push(
        pageId: unsubscribedFeedUrl,
        builder: (_) => const Scaffold(body: Text('Podcast Page')),
      );
      await tester.pumpAndSettle();

      expect(routingManager.currentRouteName, equals(unsubscribedFeedUrl));
      expect(routingManager.selectedPageId, equals(unsubscribedFeedUrl));
      // Must NOT overwrite SPKeys.selectedPage
      expect(
        settingsService.getString(SPKeys.selectedPage),
        equals(PageIDs.discover),
      );
    },
  );
}
