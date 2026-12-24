import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../common/data/audio.dart';
import '../../common/view/adaptive_multi_layout_body.dart';
import '../../common/view/audio_page_header.dart';
import '../../common/view/audio_page_type.dart';
import '../../common/view/audio_tile_option_button.dart';
import '../../common/view/avatar_play_button.dart';
import '../../common/view/genre_bar.dart';
import '../../common/view/header_bar.dart';
import '../../common/view/like_all_icon_button.dart';
import '../../common/view/progress.dart';
import '../../common/view/sliver_local_audio_tile_list.dart';
import '../../common/theme/app_dimens.dart';
import '../../dependencies.dart';
import '../../extensions/build_context_x.dart';
import '../../extensions/platform_x.dart';
import '../manager/album_ids_of_artist_manager.dart';
import '../manager/artist_grid_view_manager.dart';
import '../manager/find_titles_of_artist_manager.dart';
import '../service/local_audio_service.dart';
import 'album_view.dart';
import 'artist_image.dart';

import '../../app/app_router.dart';

class ArtistPage extends ConsumerWidget {
  const ArtistPage({super.key, required this.pageId});

  final String pageId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final results = ref.watch(findTitlesOfArtistManagerProvider(pageId));
    final hasData = !results.isLoading && !results.hasError;

    return Scaffold(
      appBar: isMobile && hasData ? null : const HeaderBar(),
      body: _ArtistPageBody(pageId: pageId),
    );
  }
}

class _ArtistPageBody extends ConsumerWidget {
  const _ArtistPageBody({required this.pageId});

  final String pageId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final useGridView = ref.watch(artistGridViewManagerProvider(pageId));
    final results = ref.watch(findTitlesOfArtistManagerProvider(pageId));

    if (results.isLoading) {
      return const Center(child: Progress());
    }

    if (results.hasError) {
      return Center(child: Text(results.error.toString()));
    }

    final artistAudios = results.value ?? [];

    return AdaptiveMultiLayoutBody(
      header: AudioPageHeader(
        imageRadius: BorderRadius.circular(10000),
        title: pageId,
        image: ArtistImage(
          artist: pageId,
          dimension: A.maxAudioPageHeaderHeight,
        ),
        subTitleWidget: GenreBar(audios: artistAudios),
        label: context.l10n.artist,
        onLabelTab: (text) =>
            onAlbumTap(text: text, context: context, ref: ref),
        onSubTitleTab: (text) =>
            ref.read(routerProvider).pushUnique(AppRoutes.genre(text)),
      ),
      controlPanel: _ArtistPageControlPanel(
        pageId: pageId,
        audios: artistAudios,
      ),
      sliverBody: (constraints) => useGridView
          ? _AlbumsOfArtistGridView(artist: pageId)
          : SliverPadding(
              padding: const EdgeInsetsGeometry.symmetric(
                horizontal: A.smallSpacing,
              ),
              sliver: SliverLocalAudioTileList(
                audios: artistAudios,
                pageId: pageId,
                audioPageType: AudioPageType.artist,
                onSubTitleTab: (text) =>
                    onAlbumTap(text: text, context: context, ref: ref),
                constraints: constraints,
                startNewPlaylistOnTap: true,
              ),
            ),
    );
  }

  Future<void> onAlbumTap({
    required String text,
    required BuildContext context,
    required WidgetRef ref,
  }) async {
    final id = await di<LocalAudioService>().findAlbumIdForArtistAndAlbum(
      artist: pageId,
      album: text,
    );

    if (id == null) {
      context.toast(Text(context.l10n.nothingFound));
      return;
    }

    ref.read(routerProvider).pushUnique(AppRoutes.album(id));
  }
}

class _AlbumsOfArtistGridView extends ConsumerWidget {
  const _AlbumsOfArtistGridView({required this.artist});

  final String artist;

  @override
  Widget build(BuildContext context, WidgetRef ref) => SliverPadding(
    padding: const EdgeInsets.symmetric(horizontal: A.largeSpacing),
    sliver: AlbumsView(
      albumIDs: ref.watch(albumIDsOfArtistManagerProvider(artist)).value,
    ),
  );
}

class _ArtistPageControlPanel extends ConsumerWidget {
  const _ArtistPageControlPanel({required this.audios, required this.pageId});

  final List<Audio> audios;
  final String pageId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final useGridView = ref.watch(artistGridViewManagerProvider(pageId));

    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      spacing: A.smallestSpacing,
      children: [
        IconButton(
          icon: Icon(context.icons.grid),
          isSelected: useGridView,
          onPressed: () => ref
              .read(artistGridViewManagerProvider(pageId).notifier)
              .setUseArtistGridView(true),
        ),
        IconButton(
          icon: Icon(context.icons.list),
          isSelected: !useGridView,
          onPressed: () => ref
              .read(artistGridViewManagerProvider(pageId).notifier)
              .setUseArtistGridView(false),
        ),
        AvatarPlayButton(pageId: pageId, audioPageType: AudioPageType.artist),
        LikeAllIconButton(audios: audios),
        AudioTileOptionButton(
          audios: audios,
          playlistId: pageId,
          allowRemove: false,
          searchTerm: pageId,
          title: Text(pageId),
          subTitle: const SizedBox.shrink(),
        ),
      ],
    );
  }
}
