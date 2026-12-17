import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:musicpod/common/data/audio.dart';
import 'package:musicpod/common/data/audio_type.dart';
import 'package:musicpod/common/persistence/database.dart';
import 'package:musicpod/radio/data/radio_exceptions.dart';
import 'package:musicpod/radio/persistence/radio_dao.dart';
import 'package:musicpod/radio/service/radio_service.dart';

import 'radio_service_test.mocks.dart';

const Audio sixFortyStation = Audio(
  url: 'http://radio.6forty.com:8000/6forty',
  audioType: AudioType.radio,
);

@GenerateMocks([Database])
Future<void> main() async {
  late RadioService service;
  String? host;

  group('radio tests', () {
    setUpAll(() async {
      service = RadioService(dao: RadioDao(db: MockDatabase()));
      try {
        host = await service.connectToServer();
      } on Exception {
        host = null;
      }
    });

    bool skipIfOffline() {
      if (host == null) {
        markTestSkipped('RadioBrowser servers are currently unavailable');
        return true;
      }
      return false;
    }

    test('initRadioService', () {
      if (skipIfOffline()) return;
      expect(host != null, true);
    });

    test('find6forty', () async {
      if (skipIfOffline()) return;
      final result = await service.search(name: '6forty', limit: 10);
      expect(result?.isNotEmpty, true);
      expect(result?.any((e) => e.title?.contains('6forty') ?? false), true);
      expect(result?.any((e) => e.url == sixFortyStation.url), true);
    });

    test('findByName', () async {
      if (skipIfOffline()) return;
      final result = await service.search(name: 'WDR', limit: 10);
      expect(result?.isNotEmpty, true);
      expect(
        result?.any((e) => e.title?.toLowerCase().contains('wdr') ?? false),
        true,
      );
    });

    test('findByCountry', () async {
      if (skipIfOffline()) return;
      final result = await service.search(country: 'Germany', limit: 10);
      expect(result?.isNotEmpty, true);
    });

    test('findByTag', () async {
      if (skipIfOffline()) return;
      final result = await service.search(tag: 'metal', limit: 10);
      expect(result?.isNotEmpty, true);
    });

    test('findByState', () async {
      if (skipIfOffline()) return;
      final result = await service.search(state: 'nordrhein', limit: 10);
      expect(result?.isNotEmpty, true);
    });

    test('serverUnavailable', () async {
      final serviceWithInvalidHost = RadioService(
        dao: RadioDao(db: MockDatabase()),
      );
      await expectLater(
        serviceWithInvalidHost.connectToServer(
          newHosts: ['http://invalidhost:8000'],
        ),
        throwsA(isA<RadioBrowserServerUnavailableException>()),
      );
    });
  });
}
