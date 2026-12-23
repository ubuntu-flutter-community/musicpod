import 'package:flutter/material.dart';

import '../../common/data/audio_type.dart';
import '../../common/theme/app_colors.dart';
import '../../common/theme/app_dimens.dart';
import '../../common/view/audio_page_type.dart';
import '../../common/view/side_bar_fall_back_image.dart';
import '../../extensions/build_context_x.dart';
import '../../local_audio/view/album_page.dart';
import '../../local_audio/view/liked_audio_page.dart';
import '../../podcasts/view/podcast_page_side_bar_icon.dart';
import '../../podcasts/view/podcast_page_title.dart';
import '../../radio/view/station_page_icon.dart';
import '../../radio/view/station_title.dart';
import '../app_router.dart';
import '../page_ids.dart';
import 'main_page_icon.dart';
import 'master_item.dart';

Iterable<MasterItem> permanentMasterItems = [
  MasterItem(
    titleBuilder: (context) => Text(context.l10n.discover),
    iconBuilder: (_) =>
        Builder(builder: (context) => Icon(context.icons.explore)),
    pageId: PageIDs.discover,
    location: AppRoutes.discover,
    audioPageType: AudioPageType.none,
  ),
  MasterItem(
    titleBuilder: (context) => Text(context.l10n.local),
    iconBuilder: (selected) =>
        MainPageIcon(audioType: AudioType.local, selected: selected),
    pageId: PageIDs.localAudio,
    location: AppRoutes.localAudio,
    audioPageType: AudioPageType.none,
  ),
  MasterItem(
    titleBuilder: (context) => Text(context.l10n.radio),
    iconBuilder: (selected) =>
        MainPageIcon(audioType: AudioType.radio, selected: selected),
    pageId: PageIDs.radio,
    location: AppRoutes.radio,
    audioPageType: AudioPageType.none,
  ),
  MasterItem(
    titleBuilder: (context) => Text(context.l10n.podcasts),
    iconBuilder: (selected) =>
        MainPageIcon(audioType: AudioType.podcast, selected: selected),
    pageId: PageIDs.podcasts,
    location: AppRoutes.podcasts,
    audioPageType: AudioPageType.none,
  ),
  MasterItem(
    iconBuilder: (selected) =>
        Builder(builder: (context) => Icon(context.icons.plus)),
    titleBuilder: (context) => Text(context.l10n.add),
    pageId: PageIDs.customContent,
    location: AppRoutes.customContent,
    audioPageType: AudioPageType.none,
  ),
  MasterItem(
    titleBuilder: (context) => Text(context.l10n.likedSongs),
    pageId: PageIDs.likedAudios,
    location: AppRoutes.likedAudios,
    subtitleBuilder: (context) => Text(context.l10n.playlist),
    iconBuilder: (selected) => LikedAudioPageIcon(selected: selected),
    audioPageType: AudioPageType.likedAudio,
  ),
  MasterItem(
    titleBuilder: (context) => Text(context.l10n.settings),
    iconBuilder: (selected) => Builder(
      builder: (context) => Icon(
        selected ? context.icons.settingsFilled : context.icons.settings,
      ),
    ),
    pageId: PageIDs.settings,
    location: AppRoutes.settings,
    audioPageType: AudioPageType.none,
  ),
];

Iterable<MasterItem> createPlaylistMasterItems(List<String> playlistIDs) =>
    playlistIDs.map(
      (id) => MasterItem(
        titleBuilder: (context) => Text(id),
        subtitleBuilder: (context) => Text(context.l10n.playlist),
        pageId: id,
        location: AppRoutes.playlist(id),
        iconBuilder: (selected) => SideBarFallBackImage(
          color: AppColors.alphabetColor(id),
          child: Builder(builder: (context) => Icon(context.icons.playlist)),
        ),
        audioPageType: AudioPageType.playlist,
      ),
    );

Iterable<MasterItem> createStarredStationsMasterItems(
  Set<String> starredStationIDs,
) => starredStationIDs.map(
  (uuid) => MasterItem(
    titleBuilder: (_) => StationTitle(uuid: uuid),
    subtitleBuilder: (context) => Text(context.l10n.station),
    pageId: uuid,
    location: AppRoutes.station(uuid),
    iconBuilder: (selected) => StationPageIcon(
      uuid: uuid,
      selected: selected,
      dimension: A.sideBarImageSize,
    ),
    audioPageType: AudioPageType.radio,
  ),
);

Iterable<MasterItem> createPinnedAlbumsMasterItems(List<int> pinnedAlbums) =>
    pinnedAlbums.map(
      (id) => MasterItem(
        titleBuilder: (context) => AlbumPageSideBarName(albumId: id),
        subtitleBuilder: (context) => AlbumPageSideBarArtist(albumId: id),
        pageId: id.toString(),
        location: AppRoutes.album(id),
        iconBuilder: (selected) => AlbumPageSideBarIcon(albumId: id),
        audioPageType: AudioPageType.album,
      ),
    );

Iterable<MasterItem> createPodcastMasterItems(List<String> podcastFeedUrls) =>
    podcastFeedUrls.map(
      (feedUrl) => MasterItem(
        titleBuilder: (_) => PodcastPageTitle(feedUrl: feedUrl),
        subtitleBuilder: (_) => PodcastPageSubTitle(feedUrl: feedUrl),
        pageId: feedUrl,
        location: AppRoutes.podcast(feedUrl),
        iconBuilder: (selected) =>
            PodcastPageSideBarIcon(key: ValueKey(feedUrl), feedUrl: feedUrl),
        audioPageType: AudioPageType.podcast,
      ),
    );
