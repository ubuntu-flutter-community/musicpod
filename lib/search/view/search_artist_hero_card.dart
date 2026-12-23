import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/data/play_anywhere_param.dart';
import '../../app/play_anywhere_manager.dart';
import '../../app/routing_manager.dart';
import '../../common/data/audio.dart';
import '../../common/theme/app_dimens.dart';
import '../../common/view/audio_page_type.dart';
import '../../common/view/audio_tile_image.dart';
import '../../extensions/build_context_x.dart';
import '../../extensions/duration_x.dart';
import '../../extensions/theme_data_x.dart';
import '../../local_audio/manager/find_titles_of_artist_manager.dart';
import '../../local_audio/view/artist_image.dart';
import '../../local_audio/view/artist_page.dart';
import '../../player/manager/current_audio_manager.dart';
import '../../player/manager/play_pause_manager.dart';
import '../../player/manager/shuffle_manager.dart';

class SearchArtistHeroCard extends ConsumerWidget {
  const SearchArtistHeroCard({super.key, required this.artist});

  static const int _previewTrackLimit = 3;

  final String artist;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colorScheme = context.colorScheme;
    final previewTracks =
        ref
            .watch(
              findTitlesOfArtistManagerProvider(
                artist,
                limit: _previewTrackLimit,
              ),
            )
            .value ??
        const <Audio>[];

    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(A.containerRadius),
      clipBehavior: Clip.antiAlias,
      child: Ink(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              colorScheme.surfaceContainerHigh,
              colorScheme.surfaceContainerLow,
            ],
          ),
          borderRadius: BorderRadius.circular(A.containerRadius),
          border: Border.all(
            color: colorScheme.outlineVariant.withValues(alpha: 0.35),
          ),
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final twoColumns =
                constraints.maxWidth >= A.artistHeroTwoColumnBreakPoint &&
                previewTracks.isNotEmpty;

            if (twoColumns) {
              return IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: _ArtistHeroIdentity(
                        artist: artist,
                        hasTracks: previewTracks.isNotEmpty,
                      ),
                    ),
                    VerticalDivider(
                      width: 1,
                      thickness: 1,
                      color: colorScheme.outlineVariant.withValues(alpha: 0.35),
                    ),
                    Expanded(
                      child: _ArtistHeroTrackList(
                        artist: artist,
                        previewTracks: previewTracks,
                      ),
                    ),
                  ],
                ),
              );
            }

            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _ArtistHeroIdentity(
                  artist: artist,
                  hasTracks: previewTracks.isNotEmpty,
                ),
                if (previewTracks.isNotEmpty) ...[
                  Divider(
                    height: 1,
                    thickness: 1,
                    color: colorScheme.outlineVariant.withValues(alpha: 0.35),
                  ),
                  _ArtistHeroTrackList(
                    artist: artist,
                    previewTracks: previewTracks,
                  ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}

class _ArtistHeroIdentity extends ConsumerWidget {
  const _ArtistHeroIdentity({required this.artist, required this.hasTracks});

  final String artist;
  final bool hasTracks;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final colorScheme = context.colorScheme;

    return InkWell(
      onTap: () => ref
          .read(routingManagerProvider.notifier)
          .push(
            pageId: artist,
            builder: (_) => ArtistPage(pageId: artist),
          ),
      child: Stack(
        children: [
          PositionedDirectional(
            top: A.compactSpacing,
            end: A.compactSpacing,
            child: Icon(
              context.icons.chevron,
              size: A.iconSize,
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(A.largeSpacing),
            child: Center(
              child: Row(
                spacing: A.defaultSpacing,
                children: [
                  ArtistImage(
                    artist: artist,
                    dimension: A.artistHeroAvatarSize,
                  ),
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(right: A.largeSpacing),
                          child: Text(
                            artist,
                            style: context.textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(height: A.tinySpacing),
                        Text(
                          l10n.artist,
                          style: context.textTheme.bodyMedium?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (hasTracks) ...[
                          const SizedBox(height: A.compactSpacing),
                          Wrap(
                            spacing: A.smallSpacing,
                            runSpacing: A.smallSpacing,
                            children: [
                              FilledButton.icon(
                                onPressed: () => ref
                                    .read(playAnywhereManagerProvider.notifier)
                                    .play(
                                      PlayAnywhereParam(
                                        pageId: artist,
                                        audioPageType: AudioPageType.artist,
                                      ),
                                    ),
                                icon: Icon(
                                  context.icons.playFilled,
                                  size: A.iconSize,
                                ),
                                label: Text(l10n.play),
                              ),
                              OutlinedButton.icon(
                                onPressed: () async {
                                  final tracks =
                                      await ref.read(
                                        findTitlesOfArtistManagerProvider(
                                          artist,
                                        ).future,
                                      ) ??
                                      const <Audio>[];
                                  if (tracks.isEmpty) return;
                                  final startIndex = math.Random().nextInt(
                                    tracks.length,
                                  );
                                  await ref
                                      .read(playPauseManagerProvider.notifier)
                                      .play(
                                        audios: tracks,
                                        index: startIndex,
                                        listName: artist,
                                      );
                                  await ref
                                      .read(shuffleManagerProvider.notifier)
                                      .setShuffle(true);
                                },
                                icon: Icon(
                                  context.icons.shuffle,
                                  size: A.iconSize,
                                ),
                                label: Text(l10n.shuffle),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ArtistHeroTrackList extends ConsumerWidget {
  const _ArtistHeroTrackList({
    required this.artist,
    required this.previewTracks,
  });

  final String artist;
  final List<Audio> previewTracks;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentAudio = ref.watch(currentAudioManagerProvider);

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: A.smallSpacing,
        vertical: A.smallSpacing,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (var i = 0; i < previewTracks.length; i++)
            _ArtistHeroTrackRow(
              audio: previewTracks[i],
              selected: currentAudio?.path == previewTracks[i].path,
              onTap: () async {
                final allTracks =
                    await ref.read(
                      findTitlesOfArtistManagerProvider(artist).future,
                    ) ??
                    previewTracks;
                final tracks = allTracks.isNotEmpty ? allTracks : previewTracks;
                await ref
                    .read(playPauseManagerProvider.notifier)
                    .play(audios: tracks, index: i, listName: artist);
              },
            ),
        ],
      ),
    );
  }
}

class _ArtistHeroTrackRow extends StatelessWidget {
  const _ArtistHeroTrackRow({
    required this.audio,
    required this.selected,
    required this.onTap,
  });

  final Audio audio;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = context.theme;
    final colorScheme = context.colorScheme;
    final duration = audio.durationMs != null
        ? Duration(milliseconds: audio.durationMs!.toInt()).formattedTime
        : null;
    final subtitleParts = [
      if (audio.album?.isNotEmpty == true) audio.album!,
      if (duration != null) duration,
    ];

    return InkWell(
      borderRadius: BorderRadius.circular(A.buttonRadius),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: A.smallSpacing,
          vertical: A.smallSpacing,
        ),
        child: Row(
          spacing: A.compactSpacing,
          children: [
            AudioTileImage(size: A.audioTrackWidth, audio: audio),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    audio.title ?? l10n.unknown,
                    style: context.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w500,
                      color: selected ? theme.contrastyPrimary : null,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (subtitleParts.isNotEmpty)
                    Text(
                      subtitleParts.join(' · '),
                      style: context.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
