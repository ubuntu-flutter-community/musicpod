import 'package:cached_network_image_ce/cached_network_image.dart';
import 'package:get_it/get_it.dart';
import 'package:github/github.dart';
import 'package:musicpod/app/routing_manager.dart';
import 'package:musicpod/cast/service/cast_service.dart';
import 'package:musicpod/common/persistence/database.dart';
import 'package:musicpod/expose/service/expose_service.dart';
import 'package:musicpod/external_path/service/secure_bookmark_service.dart';
import 'package:musicpod/local_audio/persistence/local_audio_dao.dart';
import 'package:musicpod/local_audio/service/local_audio_service.dart';
import 'package:musicpod/local_audio/service/local_cover_service.dart';
import 'package:musicpod/lyrics/lyrics_service.dart';
import 'package:musicpod/player/persistence/player_dao.dart';
import 'package:musicpod/player/service/media_kit_service.dart';
import 'package:musicpod/player/service/player_service.dart';
import 'package:musicpod/podcasts/service/download_service.dart';
import 'package:musicpod/podcasts/service/podcast_service.dart';
import 'package:musicpod/radio/service/online_art_service.dart';
import 'package:musicpod/radio/service/radio_service.dart';
import 'package:musicpod/settings/service/settings_service.dart';

import 'test_mocks/test_mocks.mocks.dart';

export 'test_mocks/test_mocks.mocks.dart';

/// Signature for registering a mock instance under its interface type [T].
typedef ServiceRegistrar = void Function<T extends Object>(T instance);

/// Pushes a new [GetIt] test scope with:
/// - [mocks]: service types (e.g. `[PlayerService, SettingsService]`) that
///   will be automatically instantiated from `test_mocks.mocks.dart`.
/// - [register]: optional callback to register pre-configured mock instances
///   via `register<MyService>(myMock)`.
///
/// Always pair with [popTestScope] in `tearDown()`.
void pushTestScope({
  List<Type> mocks = const [],
  void Function(ServiceRegistrar register)? register,
}) {
  GetIt.instance.pushNewScope(
    init: (getIt) {
      for (final type in mocks) {
        _registerMockForType(getIt, type);
      }

      register?.call(<T extends Object>(instance) {
        if (getIt.isRegistered<T>()) {
          getIt.unregister<T>();
        }
        getIt.registerSingleton<T>(instance);
      });
    },
  );
}

/// Convenience helper to access a registered mock from [GetIt] in tests.
T testMock<T extends Object>() => GetIt.instance<T>();

/// Pops the current [GetIt] test scope if one was pushed.
Future<void> popTestScope() async {
  if (GetIt.instance.currentScopeName != null) {
    await GetIt.instance.popScope();
  }
}

void _registerMockForType(GetIt getIt, Type type) {
  if (type == BaseCacheManager) {
    getIt.registerSingleton<BaseCacheManager>(MockBaseCacheManager());
  } else if (type == CastService) {
    getIt.registerSingleton<CastService>(MockCastService());
  } else if (type == Database) {
    getIt.registerSingleton<Database>(MockDatabase());
  } else if (type == DownloadService) {
    getIt.registerSingleton<DownloadService>(MockDownloadService());
  } else if (type == ExposeService) {
    getIt.registerSingleton<ExposeService>(MockExposeService());
  } else if (type == GitHub) {
    getIt.registerSingleton<GitHub>(MockGitHub());
  } else if (type == LocalAudioDao) {
    getIt.registerSingleton<LocalAudioDao>(MockLocalAudioDao());
  } else if (type == LocalAudioService) {
    getIt.registerSingleton<LocalAudioService>(MockLocalAudioService());
  } else if (type == LocalCoverService) {
    getIt.registerSingleton<LocalCoverService>(MockLocalCoverService());
  } else if (type == LocalLyricsService) {
    getIt.registerSingleton<LocalLyricsService>(MockLocalLyricsService());
  } else if (type == MediaKitService) {
    getIt.registerSingleton<MediaKitService>(MockMediaKitService());
  } else if (type == OnlineArtService) {
    getIt.registerSingleton<OnlineArtService>(MockOnlineArtService());
  } else if (type == OnlineLyricsService) {
    getIt.registerSingleton<OnlineLyricsService>(MockOnlineLyricsService());
  } else if (type == PlayerDao) {
    getIt.registerSingleton<PlayerDao>(MockPlayerDao());
  } else if (type == PlayerService) {
    getIt.registerSingleton<PlayerService>(MockPlayerService());
  } else if (type == PodcastService) {
    getIt.registerSingleton<PodcastService>(MockPodcastService());
  } else if (type == RadioService) {
    getIt.registerSingleton<RadioService>(MockRadioService());
  } else if (type == RepositoriesService) {
    getIt.registerSingleton<RepositoriesService>(MockRepositoriesService());
  } else if (type == RoutingManager) {
    getIt.registerSingleton<RoutingManager>(MockRoutingManager());
  } else if (type == SecureBookmarkService) {
    getIt.registerSingleton<SecureBookmarkService>(MockSecureBookmarkService());
  } else if (type == SettingsService) {
    getIt.registerSingleton<SettingsService>(MockSettingsService());
  } else {
    throw ArgumentError(
      'No default mock generator found in test_mocks.dart for type $type. '
      'Register it via register: (reg) => reg<$type>(...) or add it to test_scope_helper.',
    );
  }
}
