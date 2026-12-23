import 'dart:math' as math;

import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/page_ids.dart';
import '../../app/routing_manager.dart';
import '../../common/theme/app_dimens.dart';
import '../../common/theme/app_layout.dart';
import '../../common/view/audio_tile_image.dart';
import '../../common/view/audio_tile_option_button.dart';
import '../../common/view/media_tile_card.dart';
import '../../common/view/progress.dart';
import '../../common/view/scrollable_horizontal_bar.dart';
import '../../discover/view/discover_genre_tile.dart';
import '../../discover/view/discover_section_header.dart';
import '../../extensions/build_context_x.dart';
import '../../local_audio/view/album_page.dart';
import '../../local_audio/view/artist_image.dart';
import '../../local_audio/view/artist_page.dart';
import '../../local_audio/view/genre_page.dart';
import '../../local_audio/view/playlist_page.dart';
import '../../player/manager/current_audio_manager.dart';
import '../../player/manager/play_pause_manager.dart';
import '../manager/local_quick_search_manager.dart';
import 'search_artist_hero_card.dart';
import 'search_results_chip_strip.dart';
import 'search_results_sub_header.dart';
import 'search_section_results_page.dart';

class SliverSearchResultsLocal extends ConsumerWidget {
  const SliverSearchResultsLocal({
    super.key,
    required this.query,
    this.showTrailingDivider = false,
    this.isPreview = true,
  });

  static const int _previewStripLimit = 10;
  static const int _previewTitlesLimit = 6;

  final String query;
  final bool showTrailingDivider;
  final bool isPreview;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final searchAsync = ref.watch(localQuickSearchManagerProvider(query));
    final currentAudio = ref.watch(currentAudioManagerProvider);

    return searchAsync.when(
      loading: () => const SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsets.all(A.defaultSpacing),
          child: Center(child: Progress()),
        ),
      ),
      error: (_, _) => const SliverToBoxAdapter(child: SizedBox.shrink()),
      data: (result) {
        if (result == null) {
          return const SliverToBoxAdapter(child: SizedBox.shrink());
        }

        final titles = result.titles ?? const [];
        final albums = result.albums ?? const [];
        final artists = result.artists ?? const [];
        final genres = result.genres ?? const [];
        final playlists = result.playlists ?? const [];

        if (titles.isEmpty &&
            albums.isEmpty &&
            artists.isEmpty &&
            genres.isEmpty &&
            playlists.isEmpty) {
          return const SliverToBoxAdapter(child: SizedBox.shrink());
        }

        final normalizedQuery = query.trim().toLowerCase();
        final exactArtist = artists.firstWhereOrNull(
          (a) => a.toLowerCase() == normalizedQuery,
        );
        final remainingArtists = exactArtist == null
            ? artists
            : artists.where((a) => a != exactArtist).toList();

        final visibleAlbums = isPreview
            ? albums.take(_previewStripLimit).toList()
            : albums;
        final visibleArtists = isPreview
            ? remainingArtists.take(_previewStripLimit).toList()
            : remainingArtists;
        final visibleGenres = isPreview
            ? genres.take(_previewStripLimit).toList()
            : genres;
        final visiblePlaylists = isPreview
            ? playlists.take(_previewStripLimit).toList()
            : playlists;
        final visibleTitlesCount = isPreview
            ? math.min(titles.length, _previewTitlesLimit)
            : titles.length;

        return SliverPadding(
          padding: AppLayout.gridPadding.copyWith(
            top: 0,
            bottom: isPreview ? A.bigSpacing : null,
          ),
          sliver: SliverMainAxisGroup(
            slivers: [
              if (isPreview)
                SliverToBoxAdapter(
                  child: DiscoverSectionHeader(
                    title: l10n.localAudio,
                    trailing: TextButton(
                      onPressed: () => ref
                          .read(routingManagerProvider.notifier)
                          .push(
                            pageId: PageIDs.searchLocal(query),
                            builder: (_) => SearchSectionResultsPage(
                              query: query,
                              section: SearchResultsSection.local,
                            ),
                          ),
                      child: Text(l10n.more),
                    ),
                  ),
                ),
              if (exactArtist != null)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: A.largeSpacing),
                    child: SearchArtistHeroCard(artist: exactArtist),
                  ),
                ),
              if (visibleAlbums.isNotEmpty)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: A.largeSpacing),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SearchResultsSubHeader(title: l10n.albums),
                        SizedBox(
                          height: A.mediaTileCardHeight,
                          child: ScrollableHorizontalBar(
                            scrollViewBuilder: (context, controller) =>
                                ListView.separated(
                                  controller: controller,
                                  scrollDirection: Axis.horizontal,
                                  itemCount: visibleAlbums.length,
                                  separatorBuilder: (_, _) =>
                                      const SizedBox(width: A.compactSpacing),
                                  itemBuilder: (context, index) {
                                    final albumId = visibleAlbums[index];
                                    return SizedBox(
                                      width: A.mediaTileCardWidth,
                                      child: MediaTileCard(
                                        leading: AlbumPageSideBarIcon(
                                          albumId: albumId,
                                          dimension: A.mediaTileImageSize,
                                        ),
                                        title: AlbumPageSideBarName(
                                          albumId: albumId,
                                        ),
                                        subtitle: AlbumPageSideBarArtist(
                                          albumId: albumId,
                                        ),

                                        onTap: () => ref
                                            .read(
                                              routingManagerProvider.notifier,
                                            )
                                            .push(
                                              pageId: albumId.toString(),
                                              builder: (_) =>
                                                  AlbumPage(id: albumId),
                                            ),
                                      ),
                                    );
                                  },
                                ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              if (visibleArtists.isNotEmpty)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: A.largeSpacing),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SearchResultsSubHeader(title: l10n.artists),
                        SizedBox(
                          height: A.mediaTileCardHeight,
                          child: ScrollableHorizontalBar(
                            scrollViewBuilder: (context, controller) =>
                                ListView.separated(
                                  controller: controller,
                                  scrollDirection: Axis.horizontal,
                                  itemCount: visibleArtists.length,
                                  separatorBuilder: (_, _) =>
                                      const SizedBox(width: A.compactSpacing),
                                  itemBuilder: (context, index) {
                                    final artist = visibleArtists[index];
                                    return SizedBox(
                                      width: A.mediaTileCardWidth,
                                      child: MediaTileCard(
                                        leading: ArtistImage(
                                          artist: artist,
                                          dimension: A.mediaTileImageSize,
                                        ),
                                        title: Text(artist),
                                        subtitle: Text(l10n.artist),
                                        onTap: () => ref
                                            .read(
                                              routingManagerProvider.notifier,
                                            )
                                            .push(
                                              pageId: artist,
                                              builder: (_) =>
                                                  ArtistPage(pageId: artist),
                                            ),
                                      ),
                                    );
                                  },
                                ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              if (visibleGenres.isNotEmpty)
                SliverToBoxAdapter(
                  child: SearchResultsChipStrip(
                    title: l10n.genres,
                    tiles: [
                      for (final genre in visibleGenres)
                        DiscoverGenreTile(
                          label: genre,
                          trailing: Icon(
                            context.icons.explore,
                            size: A.tinyButtonIconSize,
                          ),
                          onTap: () => ref
                              .read(routingManagerProvider.notifier)
                              .push(
                                pageId: genre,
                                builder: (_) => GenrePage(genre: genre),
                              ),
                        ),
                    ],
                  ),
                ),
              if (visiblePlaylists.isNotEmpty)
                SliverToBoxAdapter(
                  child: SearchResultsChipStrip(
                    title: l10n.playlists,
                    tiles: [
                      for (final playlist in visiblePlaylists)
                        DiscoverGenreTile(
                          label: playlist,
                          trailing: Icon(
                            context.icons.playlist,
                            size: A.tinyButtonIconSize,
                          ),
                          onTap: () => ref
                              .read(routingManagerProvider.notifier)
                              .push(
                                pageId: playlist,
                                builder: (_) => PlaylistPage(pageId: playlist),
                              ),
                        ),
                    ],
                  ),
                ),
              if (visibleTitlesCount > 0) ...[
                SliverToBoxAdapter(
                  child: SearchResultsSubHeader(title: l10n.titles),
                ),
                SliverGrid.builder(
                  itemCount: visibleTitlesCount,
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: A.playerExplorerWidth,
                    mainAxisExtent: A.mediaTileCardHeight,
                    crossAxisSpacing: A.defaultSpacing,
                    mainAxisSpacing: A.compactSpacing,
                  ),
                  itemBuilder: (context, index) {
                    final audio = titles[index];
                    final selected = currentAudio?.path == audio.path;
                    return MediaTileCard(
                      selected: selected,
                      leading: AudioTileImage(
                        size: A.mediaTileImageSize,
                        audio: audio,
                      ),
                      trailing: AudioTileOptionButton(
                        audios: [audio],
                        playlistId: audio.toString(),
                        allowRemove: false,
                        searchTerm: '${audio.artist} - ${audio.title}',
                        title: Text(audio.title ?? l10n.unknown),
                        subTitle: Text(audio.artist ?? l10n.unknown),
                      ),
                      title: Text(audio.title ?? l10n.unknown),
                      subtitle:
                          (audio.artist?.isNotEmpty == true ||
                              audio.album?.isNotEmpty == true)
                          ? Text(
                              [
                                if (audio.artist?.isNotEmpty == true)
                                  audio.artist!,
                                if (audio.album?.isNotEmpty == true)
                                  audio.album!,
                              ].join(' · '),
                            )
                          : null,
                      onTap: () => ref
                          .read(playPauseManagerProvider.notifier)
                          .play(
                            audios: titles,
                            index: index,
                            listName: PageIDs.search(query),
                          ),
                    );
                  },
                ),
              ],
              if (showTrailingDivider)
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.only(top: A.bigSpacing),
                    child: Divider(height: 0.1, thickness: 0.0),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
