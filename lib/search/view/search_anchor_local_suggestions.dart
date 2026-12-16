import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/routing_manager.dart';
import '../../common/theme/app_dimens.dart';
import '../../common/view/audio_tile_image.dart';
import '../../common/view/icons.dart';
import '../../common/view/progress.dart';
import '../../extensions/build_context_x.dart';
import '../../local_audio/view/album_page.dart';
import '../../local_audio/view/artist_page.dart';
import '../../local_audio/view/genre_page.dart';
import '../../local_audio/view/playlist_page.dart';
import '../../player/manager/play_pause_manager.dart';
import '../manager/local_quick_search_manager.dart';

class SearchAnchorLocalSuggestions extends ConsumerWidget {
  const SearchAnchorLocalSuggestions({
    super.key,
    required this.query,
    required this.onDismiss,
  });

  final String query;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final trimmed = query.trim();
    if (trimmed.isEmpty) return const SizedBox.shrink();

    final quickSearchAsync = ref.watch(
      localQuickSearchManagerProvider(trimmed),
    );

    return quickSearchAsync.when(
      loading: () => const Padding(
        padding: EdgeInsets.all(A.smallSpacing),
        child: Center(child: Progress()),
      ),
      error: (_, _) => const SizedBox.shrink(),
      data: (result) {
        if (result == null) return const SizedBox.shrink();

        final titles = (result.titles ?? const []).take(5).toList();
        final albums = (result.albums ?? const []).take(3).toList();
        final artists = (result.artists ?? const []).take(3).toList();
        final genres = (result.genres ?? const []).take(2).toList();
        final playlists = (result.playlists ?? const []).take(2).toList();

        if (titles.isEmpty &&
            albums.isEmpty &&
            artists.isEmpty &&
            genres.isEmpty &&
            playlists.isEmpty) {
          return ListTile(
            dense: true,
            title: Text(
              l10n.nothingFound,
              style: context.textTheme.bodySmall?.copyWith(
                color: context.colorScheme.onSurfaceVariant,
              ),
            ),
          );
        }

        return Column(
          mainAxisSize: MainAxisSize.min,
          spacing: A.tinySpacing,
          children: [
            for (final audio in titles)
              ListTile(
                dense: true,
                leading: AudioTileImage(size: A.extraBigSpacing, audio: audio),
                title: Text(
                  audio.title ?? l10n.unknown,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                subtitle: Text(
                  audio.artist ?? l10n.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                onTap: () {
                  onDismiss();
                  ref
                      .read(playPauseManagerProvider.notifier)
                      .play(
                        audios: [audio],
                        listName: audio.path ?? audio.title ?? '',
                      );
                },
              ),
            for (final albumId in albums)
              ListTile(
                dense: true,
                leading: AlbumPageSideBarIcon(albumId: albumId),
                title: AlbumPageSideBarName(albumId: albumId),
                subtitle: AlbumPageSideBarArtist(albumId: albumId),
                onTap: () {
                  onDismiss();
                  ref
                      .read(routingManagerProvider.notifier)
                      .push(
                        pageId: albumId.toString(),
                        builder: (_) => AlbumPage(id: albumId),
                      );
                },
              ),
            for (final artist in artists)
              ListTile(
                dense: true,
                leading: Icon(Iconz.artist),
                title: Text(
                  artist,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                subtitle: Text(l10n.artist),
                onTap: () {
                  onDismiss();
                  ref
                      .read(routingManagerProvider.notifier)
                      .push(
                        pageId: artist,
                        builder: (_) => ArtistPage(pageId: artist),
                      );
                },
              ),
            for (final genre in genres)
              ListTile(
                dense: true,
                leading: Icon(Iconz.explore),
                title: Text(
                  genre,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                subtitle: Text(l10n.genre),
                onTap: () {
                  onDismiss();
                  ref
                      .read(routingManagerProvider.notifier)
                      .push(
                        pageId: genre,
                        builder: (_) => GenrePage(genre: genre),
                      );
                },
              ),
            for (final playlist in playlists)
              ListTile(
                dense: true,
                leading: Icon(Iconz.playlist),
                title: Text(
                  playlist,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                subtitle: Text(l10n.playlist),
                onTap: () {
                  onDismiss();
                  ref
                      .read(routingManagerProvider.notifier)
                      .push(
                        pageId: playlist,
                        builder: (_) => PlaylistPage(pageId: playlist),
                      );
                },
              ),
          ],
        );
      },
    );
  }
}
