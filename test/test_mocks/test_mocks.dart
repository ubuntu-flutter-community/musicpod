import 'package:cached_network_image_ce/cached_network_image.dart';
import 'package:github/github.dart';
import 'package:mockito/annotations.dart';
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

@GenerateNiceMocks([
  MockSpec<BaseCacheManager>(),
  MockSpec<CastService>(),
  MockSpec<Database>(),
  MockSpec<DownloadService>(),
  MockSpec<ExposeService>(),
  MockSpec<GitHub>(),
  MockSpec<LocalAudioDao>(),
  MockSpec<LocalAudioService>(),
  MockSpec<LocalCoverService>(),
  MockSpec<LocalLyricsService>(),
  MockSpec<MediaKitService>(),
  MockSpec<OnlineArtService>(),
  MockSpec<OnlineLyricsService>(),
  MockSpec<PlayerDao>(),
  MockSpec<PlayerService>(),
  MockSpec<PodcastService>(),
  MockSpec<RadioService>(),
  MockSpec<RepositoriesService>(),
  MockSpec<RoutingManager>(),
  MockSpec<SecureBookmarkService>(),
  MockSpec<SettingsService>(),
])
void main() {}
