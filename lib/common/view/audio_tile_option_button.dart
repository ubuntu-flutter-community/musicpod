import 'dart:async';

import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/full_window_mode_manager.dart';
import '../../app/page_ids.dart';
import '../../app/routing_manager.dart';
import '../../dependencies.dart';
import '../../extensions/build_context_x.dart';
import '../../local_audio/data/playlist_action.dart';
import '../../local_audio/manager/liked_audios_manager.dart';
import '../../local_audio/manager/playlist_ids_manager.dart';
import '../../local_audio/service/local_audio_service.dart';
import '../../local_audio/view/add_to_playlist_navigator.dart';
import '../../local_audio/view/album_page.dart';
import '../../local_audio/view/artist_page.dart';
import '../../player/manager/current_audio_manager.dart';
import '../../player/manager/queue_manager.dart';
import '../../radio/manager/radio_star_station_manager.dart';
import '../../radio/view/station_page.dart';
import '../data/audio.dart';
import '../theme/app_dimens.dart';
import 'adaptive_menu_button.dart';
import 'adaptive_modal.dart';
import 'audio_tile_image.dart';
import 'meta_data_dialog.dart';
import 'stream_provider_share_button.dart';

class AudioTileOptionButton extends ConsumerWidget {
  const AudioTileOptionButton({
    super.key,
    required this.audios,
    required this.playlistId,
    required this.allowRemove,
    required this.searchTerm,
    required this.title,
    required this.subTitle,
    this.icon,
    this.enabled = true,
  });

  final String playlistId;
  final List<Audio> audios;
  final String searchTerm;
  final bool allowRemove;
  final Widget title;
  final Widget subTitle;
  final Widget? icon;
  final bool enabled;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final hasNonRadio = audios.none((e) => e.isRadio);

    return AdaptiveMenuButton(
      enabled: enabled && audios.isNotEmpty && playlistId.isNotEmpty,
      icon: icon,
      title: title,
      subtitle: subTitle,
      headerLeading: audios.isNotEmpty
          ? AudioTileImage(size: A.audioTrackWidth, audio: audios.first)
          : null,

      footer: hasNonRadio
          ? Padding(
              padding: const EdgeInsets.symmetric(horizontal: A.mediumSpacing),
              child: StreamProviderRow(
                iconColor: context.colorScheme.onSurface,
                mainAxisSize: MainAxisSize.max,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                text: searchTerm,
              ),
            )
          : null,
      actionsBuilder: (context) {
        final icons = context.icons;
        final currentAudio = ref.read(currentAudioManagerProvider);
        final currentlyLocalPlaying =
            currentAudio != null && currentAudio.isLocal;
        final isLocalOnly = audios.isNotEmpty && audios.every((e) => e.isLocal);
        final singleStation = audios.length == 1 && audios.first.isRadio
            ? audios.first
            : null;
        final isStarredStation =
            singleStation?.uuid != null &&
            (ref.read(radioStarStationManagerProvider).value ?? {}).contains(
              singleStation!.uuid,
            );

        return [
          if (singleStation != null && singleStation.uuid != null) ...[
            AdaptiveMenuAction(
              icon: isStarredStation ? icons.starFilled : icons.star,
              label: isStarredStation
                  ? l10n.removeFromCollection
                  : l10n.addToCollection,
              selected: isStarredStation,
              onTap: () => ref
                  .read(radioStarStationManagerProvider.notifier)
                  .toggleStarredStation(singleStation),
            ),
            AdaptiveMenuAction(
              icon: icons.radio,
              label: l10n.showStationPage,
              onTap: () => ref
                  .read(routingManagerProvider.notifier)
                  .push(
                    pageId: singleStation.uuid!,
                    builder: (_) => StationPage(uuid: singleStation.uuid!),
                  ),
            ),
          ],
          if (isLocalOnly)
            AdaptiveMenuAction(
              icon: icons.insertIntoQueue,
              label: currentlyLocalPlaying ? l10n.playNext : l10n.playAll,
              onTap: () {
                if (currentlyLocalPlaying) {
                  ref
                      .read(queueManagerProvider.notifier)
                      .insertIntoQueue(audios);
                  context.toast(
                    Text('${l10n.addedTo} ${l10n.queue}: $searchTerm'),
                    action: SnackBarAction(
                      label: l10n.queue,
                      onPressed: () => ref
                          .read(fullWindowModeManagerProvider.notifier)
                          .setFullWindowMode(true),
                    ),
                    showCloseIcon: true,
                  );
                } else {
                  ref
                      .read(currentAudioManagerProvider.notifier)
                      .play(audios: audios, listName: playlistId);
                }
              },
            ),
          if (allowRemove)
            AdaptiveMenuAction(
              icon: icons.remove,
              label:
                  '${l10n.removeFrom} ${playlistId == PageIDs.likedAudios ? l10n.likedSongs : playlistId}',
              onTap: () => playlistId == PageIDs.likedAudios
                  ? ref
                        .read(likedAudiosManagerProvider.notifier)
                        .removeLikedAudios(audios)
                  : ref
                        .read(playlistIDsManagerProvider.notifier)
                        .createOrChangePlaylist(
                          PlaylistChange(
                            id: playlistId,
                            audios: audios,
                            action: PlaylistAction.removeFrom,
                          ),
                        ),
            ),
          if (isLocalOnly)
            AdaptiveMenuAction(
              icon: icons.plus,
              label: '${l10n.addToPlaylist} ...',
              onTap: () => AdaptiveModal.show(
                context: context,
                title: Text(context.l10n.addToPlaylist),
                headerIcon: const SizedBox.shrink(),
                showCancel: false,
                showConfirm: false,
                content: AddToPlaylistNavigator(audios: audios),
                scrollable: true,
              ),
            ),
          if (audios.length == 1 && isLocalOnly) ...[
            AdaptiveMenuAction(
              icon: icons.artist,
              label: l10n.showArtistPage,
              onTap: () {
                final artistId = audios.firstOrNull?.artist;
                if (artistId != null) {
                  ref
                      .read(routingManagerProvider.notifier)
                      .push(
                        pageId: artistId,
                        builder: (c) => ArtistPage(pageId: artistId),
                      );
                }
              },
            ),
            AdaptiveMenuAction(
              icon: icons.album,
              label: l10n.showAlbumPage,
              onTap: () async {
                final albumId = audios.firstOrNull?.albumDbId;
                if (albumId != null) {
                  final albumAudios = await di<LocalAudioService>().findAlbum(
                    albumId,
                  );
                  if (albumAudios != null) {
                    unawaited(
                      ref
                          .read(routingManagerProvider.notifier)
                          .push(
                            pageId: albumId.toString(),
                            builder: (context) => AlbumPage(id: albumId),
                          ),
                    );
                  }
                }
              },
            ),
          ],
          if (audios.length == 1 && audios.none((e) => e.isPodcast))
            AdaptiveMenuAction(
              icon: icons.info,
              label: '${l10n.showMetaData} ...',
              onTap: () => context.dialog(
                (context) => MetaDataContent.dialog(
                  audio: audios.first,
                  pageId: playlistId,
                ),
              ),
            ),
        ];
      },
    );
  }
}
