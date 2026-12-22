import 'dart:async';

import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart' hide StreamProvider;

import '../../app/page_ids.dart';
import '../../app/routing_manager.dart';
import '../../dependencies.dart';
import '../../extensions/build_context_x.dart';
import '../../local_audio/manager/liked_audios_manager.dart';
import '../../local_audio/service/local_audio_service.dart';
import '../../local_audio/data/playlist_action.dart';
import '../../local_audio/manager/playlist_ids_manager.dart';
import '../../local_audio/view/add_to_playlist_dialog.dart';
import '../../local_audio/view/album_page.dart';
import '../../local_audio/view/artist_page.dart';
import '../../player/manager/queue_manager.dart';
import '../data/audio.dart';
import '../data/audio_type.dart';
import 'audio_tile_image.dart';
import 'like_all_icon_button.dart';
import 'meta_data_dialog.dart';
import 'spaced_divider.dart';
import 'stared_station_icon_button.dart';
import 'stream_provider_share_button.dart';
import 'theme.dart';
import 'ui_constants.dart';

class AudioTileBottomSheet extends ConsumerWidget {
  const AudioTileBottomSheet({
    super.key,
    required this.allowRemove,
    required this.playlistId,
    required this.searchTerm,
    required this.title,
    required this.subTitle,
    required this.audios,
  });

  final bool allowRemove;
  final String playlistId;
  final String searchTerm;
  final Widget title;
  final Widget subTitle;
  final List<Audio> audios;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final routingManager = ref.read(routingManagerProvider.notifier);
    return BottomSheet(
      enableDrag: false,
      onClosing: () {},
      builder: (context) {
        return SizedBox(
          height: 460,
          child: Column(
            children: [
              ListTile(
                contentPadding: const EdgeInsets.only(
                  left: 15,
                  right: 15,
                  top: 5,
                ),
                title: title,
                subtitle: subTitle,
                leading: audios.isNotEmpty
                    ? AudioTileImage(
                        size: kAudioTrackWidth,
                        audio: audios.first,
                      )
                    : null,
                trailing: audios.isNotEmpty
                    ? switch (audios.first.audioType) {
                        AudioType.radio => StaredStationIconButton(
                          audio: audios.first,
                        ),
                        AudioType.local => LikeAllIconButton(audios: audios),
                        _ => null,
                      }
                    : null,
              ),
              const SpacedDivider(
                bottom: kLargestSpace,
                top: 10,
                left: 0,
                right: 0,
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 15),
                child: SizedBox(
                  height: 100,
                  child: Row(
                    children: space(
                      widthGap: 10,
                      children: [
                        if (audios.none((e) => e.audioType == AudioType.radio))
                          Column(
                            children: [
                              _Button(
                                icon: Icon(context.icons.plus),
                                onPressed: () {
                                  context.pop();
                                  context.dialog(
                                    (context) =>
                                        AddToPlaylistDialog(audios: audios),
                                  );
                                },
                              ),
                              _ButtonLabel(label: l10n.addToPlaylist),
                            ],
                          ),
                        if (audios.none((e) => e.audioType == AudioType.radio))
                          Column(
                            children: [
                              _Button(
                                onPressed: () {
                                  ref
                                      .read(queueManagerProvider.notifier)
                                      .insertIntoQueue(audios);
                                  context
                                    ..pop()
                                    ..toast(
                                      Text(
                                        '${l10n.addedTo} ${l10n.queue}: $searchTerm',
                                      ),
                                    );
                                },
                                icon: Icon(context.icons.insertIntoQueue),
                              ),
                              _ButtonLabel(label: l10n.playNext),
                            ],
                          ),
                        if (allowRemove)
                          Column(
                            children: [
                              _Button(
                                onPressed: () {
                                  playlistId == PageIDs.likedAudios
                                      ? ProviderScope.containerOf(
                                              context,
                                              listen: false,
                                            )
                                            .read(
                                              likedAudiosManagerProvider
                                                  .notifier,
                                            )
                                            .removeLikedAudios(audios)
                                      : ProviderScope.containerOf(
                                              context,
                                              listen: false,
                                            )
                                            .read(
                                              playlistIDsManagerProvider
                                                  .notifier,
                                            )
                                            .createOrChangePlaylist(
                                              PlaylistChange(
                                                id: playlistId,
                                                audios: audios,
                                                action:
                                                    PlaylistAction.removeFrom,
                                              ),
                                            );
                                  context.pop();
                                },
                                icon: Icon(context.icons.remove),
                              ),
                              _ButtonLabel(
                                label:
                                    '${l10n.removeFrom} ${playlistId == PageIDs.likedAudios ? l10n.likedSongs : playlistId}',
                              ),
                            ],
                          ),
                        if (audios.length == 1)
                          Column(
                            children: [
                              _Button(
                                onPressed: () {
                                  context
                                    ..pop()
                                    ..dialog(
                                      (context) => MetaDataContent.dialog(
                                        audio: audios.first,
                                        pageId: playlistId,
                                      ),
                                    );
                                },
                                icon: Icon(context.icons.info),
                              ),
                              _ButtonLabel(label: l10n.showMetaData),
                            ],
                          ),
                      ].map((e) => Expanded(child: e)).toList(),
                    ),
                  ),
                ),
              ),
              if (audios.first.audioType != AudioType.radio)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: kLargestSpace),
                    child: ListView(
                      shrinkWrap: true,
                      children: [
                        ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: kSmallestSpace,
                            horizontal: kLargestSpace,
                          ),
                          leading: Icon(context.icons.artist),
                          minLeadingWidth: 2 * kLargestSpace,
                          title: Text(l10n.showArtistPage),
                          onTap: () {
                            final artistId = audios.firstOrNull?.artist;
                            if (artistId != null) {
                              routingManager.push(
                                pageId: artistId,
                                builder: (c) => ArtistPage(pageId: artistId),
                              );
                            }
                          },
                        ),
                        ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: kLargestSpace,
                            vertical: kSmallestSpace,
                          ),
                          leading: Icon(context.icons.album),
                          minLeadingWidth: 2 * kLargestSpace,
                          title: Text(l10n.showAlbumPage),
                          onTap: () async {
                            final albumId = audios.firstOrNull?.albumDbId;
                            if (albumId != null) {
                              final albumAudios = await di<LocalAudioService>()
                                  .findAlbum(albumId);
                              if (albumAudios != null) {
                                unawaited(
                                  routingManager.push(
                                    pageId: albumId.toString(),
                                    builder: (context) =>
                                        AlbumPage(id: albumId),
                                  ),
                                );
                              }
                            }
                          },
                        ),
                        StreamProviderShareButton(
                          streamProvider: StreamProvider.youTubeMusic,
                          text: searchTerm,
                          tile: true,
                        ),
                        StreamProviderShareButton(
                          text: searchTerm,
                          tile: true,
                          streamProvider: StreamProvider.spotify,
                        ),
                        StreamProviderShareButton(
                          text: searchTerm,
                          tile: true,
                          streamProvider: StreamProvider.appleMusic,
                        ),
                        StreamProviderShareButton(
                          text: searchTerm,
                          tile: true,
                          streamProvider: StreamProvider.amazonMusic,
                        ),
                        StreamProviderShareButton(
                          text: searchTerm,
                          tile: true,
                          streamProvider: StreamProvider.amazon,
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _Button extends StatelessWidget {
  const _Button({required this.icon, required this.onPressed});

  final Widget icon;
  final void Function() onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: IconButton.filledTonal(
        color: context.colorScheme.onSurface,
        style: IconButton.styleFrom(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
          backgroundColor: context.colorScheme.onSurface.withValues(alpha: 0.1),
        ),
        onPressed: onPressed,
        icon: icon,
      ),
    );
  }
}

class _ButtonLabel extends StatelessWidget {
  const _ButtonLabel({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.only(top: 10),
        child: Text(
          label,
          style: context.textTheme.labelMedium,
          overflow: TextOverflow.ellipsis,
          maxLines: 3,
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
