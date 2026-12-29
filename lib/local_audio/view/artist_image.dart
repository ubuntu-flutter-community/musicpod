import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../common/view/round_image_container.dart';
import '../../extensions/build_context_x.dart';
import '../manager/album_ids_of_artist_manager.dart';
import '../manager/local_cover_manager.dart';
import 'local_cover.dart';

class ArtistImage extends ConsumerWidget {
  const ArtistImage({super.key, required this.artist, required this.dimension});
  final String artist;
  final double dimension;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final albumIds =
        ref.watch(albumIDsOfArtistManagerProvider(artist)).value ??
        const <int>[];
    final coverAlbumIds = <int>[];
    for (final id in albumIds) {
      final hasCover = ref.watch(
        localCoverManagerProvider(id).select((v) => v.value != null),
      );
      if (hasCover) {
        coverAlbumIds.add(id);
        if (coverAlbumIds.length == 4) break;
      }
    }
    final tileDimension = coverAlbumIds.length >= 4 && dimension.isFinite
        ? dimension / 2
        : dimension;

    return RoundImageContainer(
      dimension: dimension,
      backgroundColor: context.theme.cardColor,
      images: [
        for (final id in coverAlbumIds)
          LocalCover(
            albumId: id,
            fallback: ColoredBox(color: context.theme.cardColor),
            fit: BoxFit.cover,
            dimension: tileDimension,
          ),
      ],
      fallBackText: artist,
    );
  }
}
