import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/routing_manager.dart';
import '../../common/theme/app_dimens.dart';
import '../../common/view/audio_tile_image.dart';
import '../../common/view/icons.dart';
import '../../common/view/progress.dart';
import '../../common/view/scrollable_horizontal_bar.dart';
import '../../common/view/ui_constants.dart';
import '../../discover/view/discover_genre_tile.dart';
import '../../discover/view/discover_section_header.dart';
import '../../extensions/build_context_x.dart';
import '../../local_audio/view/album_page.dart';
import '../../local_audio/view/artist_page.dart';
import '../../local_audio/view/genre_page.dart';
import '../../local_audio/view/playlist_page.dart';
import '../../player/manager/current_audio_manager.dart';
import '../../player/manager/play_pause_manager.dart';
import '../manager/local_quick_search_manager.dart';
import 'search_results_chip_strip.dart';
import 'search_results_sub_header.dart';

class SliverSearchResultsLocal extends ConsumerWidget {
  const SliverSearchResultsLocal({
    super.key,
    required this.query,
    this.showTrailingDivider = false,
  });

  final String query;
  final bool showTrailingDivider;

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

        return SliverPadding(
          padding: kGridPadding.copyWith(top: 0, bottom: A.bigSpacing),
          sliver: SliverMainAxisGroup(
            slivers: [
              SliverToBoxAdapter(
                child: DiscoverSectionHeader(title: l10n.localAudio),
              ),
              if (albums.isNotEmpty)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: A.largeSpacing),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SearchResultsSubHeader(title: l10n.albums),
                        SizedBox(
                          height: 64,
                          child: ScrollableHorizontalBar(
                            scrollViewBuilder: (context, controller) =>
                                ListView.separated(
                                  controller: controller,
                                  scrollDirection: Axis.horizontal,
                                  itemCount: albums.length,
                                  separatorBuilder: (_, _) =>
                                      const SizedBox(width: A.smallSpacing),
                                  itemBuilder: (context, index) {
                                    final albumId = albums[index];
                                    return SizedBox(
                                      width: 240,
                                      child: Material(
                                        color: context
                                            .colorScheme
                                            .surfaceContainerLow,
                                        borderRadius: BorderRadius.circular(
                                          A.buttonRadius,
                                        ),
                                        clipBehavior: Clip.antiAlias,
                                        child: ListTile(
                                          leading: AlbumPageSideBarIcon(
                                            albumId: albumId,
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
              if (artists.isNotEmpty)
                SliverToBoxAdapter(
                  child: SearchResultsChipStrip(
                    title: l10n.artists,
                    tiles: [
                      for (final artist in artists)
                        DiscoverGenreTile(
                          label: artist,
                          trailing: Icon(
                            Iconz.artist,
                            size: A.tinyButtonIconSize,
                          ),
                          onTap: () => ref
                              .read(routingManagerProvider.notifier)
                              .push(
                                pageId: artist,
                                builder: (_) => ArtistPage(pageId: artist),
                              ),
                        ),
                    ],
                  ),
                ),
              if (genres.isNotEmpty)
                SliverToBoxAdapter(
                  child: SearchResultsChipStrip(
                    title: l10n.genres,
                    tiles: [
                      for (final genre in genres)
                        DiscoverGenreTile(
                          label: genre,
                          trailing: Icon(
                            Iconz.explore,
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
              if (playlists.isNotEmpty)
                SliverToBoxAdapter(
                  child: SearchResultsChipStrip(
                    title: l10n.playlists,
                    tiles: [
                      for (final playlist in playlists)
                        DiscoverGenreTile(
                          label: playlist,
                          trailing: Icon(
                            Iconz.playlist,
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
              if (titles.isNotEmpty) ...[
                SliverToBoxAdapter(
                  child: SearchResultsSubHeader(title: l10n.titles),
                ),
                SliverList.builder(
                  itemCount: titles.length,
                  itemBuilder: (context, index) {
                    final audio = titles[index];
                    final selected = currentAudio?.path == audio.path;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: A.tinySpacing),
                      child: ListTile(
                        selected: selected,
                        leading: AudioTileImage(
                          size: kAudioTrackWidth,
                          audio: audio,
                        ),
                        title: Text(
                          audio.title ?? l10n.unknown,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        subtitle: Text(
                          [
                            if (audio.artist?.isNotEmpty == true) audio.artist!,
                            if (audio.album?.isNotEmpty == true) audio.album!,
                          ].join(' · '),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        onTap: () => ref
                            .read(playPauseManagerProvider.notifier)
                            .play(
                              audios: titles,
                              index: index,
                              listName: 'search:$query',
                            ),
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
