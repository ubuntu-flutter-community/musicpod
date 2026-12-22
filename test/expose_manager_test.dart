import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:musicpod/dependencies.dart';
import 'package:musicpod/expose/data/last_fm_credentials.dart';
import 'package:musicpod/expose/manager/expose_manager.dart';
import 'package:musicpod/expose/service/expose_service.dart';

import 'test_mocks/test_mocks.mocks.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late ProviderContainer container;
  late MockExposeService mockExposeService;
  late bool isAuthorized;

  setUp(() async {
    await GetIt.I.reset();
    mockExposeService = MockExposeService();
    isAuthorized = false;

    when(mockExposeService.isLastFmAuthorized).thenAnswer((_) => isAuthorized);
    when(mockExposeService.initListenBrains(any)).thenAnswer((_) async {});
    when(
      mockExposeService.authorizeLastFm(
        apiKey: anyNamed('apiKey'),
        apiSecret: anyNamed('apiSecret'),
      ),
    ).thenAnswer((_) async {
      isAuthorized = true;
    });

    di.registerSingleton<ExposeService>(mockExposeService);

    container = ProviderContainer();
  });

  tearDown(() {
    container.dispose();
  });

  group('ExposeManager', () {
    test('initial state reflects isLastFmAuthorized value', () {
      isAuthorized = false;
      expect(container.read(exposeManagerProvider), isFalse);

      final container2 = ProviderContainer();
      isAuthorized = true;
      expect(container2.read(exposeManagerProvider), isTrue);
      container2.dispose();
    });

    test('authorizeLastFm forwards credentials and updates state', () async {
      expect(container.read(exposeManagerProvider), isFalse);

      await container
          .read(exposeManagerProvider.notifier)
          .authorizeLastFm(
            LastFmCredentials(
              apiKey: 'test-lastfm-key',
              apiSecret: 'test-lastfm-secret',
            ),
          );

      verify(
        mockExposeService.authorizeLastFm(
          apiKey: 'test-lastfm-key',
          apiSecret: 'test-lastfm-secret',
        ),
      ).called(1);
      expect(container.read(exposeManagerProvider), isTrue);
    });

    test('initListenBrains forwards apiKey to ExposeService', () async {
      await container
          .read(exposeManagerProvider.notifier)
          .initListenBrains('test-listenbrainz-key');

      verify(
        mockExposeService.initListenBrains('test-listenbrainz-key'),
      ).called(1);
    });
  });
}
