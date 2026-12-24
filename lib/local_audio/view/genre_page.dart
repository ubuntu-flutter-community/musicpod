import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../common/theme/app_dimens.dart';
import '../../common/theme/app_layout.dart';
import '../../common/view/header_bar.dart';
import '../../extensions/build_context_x.dart';
import '../../extensions/platform_x.dart';
import '../manager/album_ids_of_genre_manager.dart';
import 'album_view.dart';

import '../../app/app_router.dart';

class GenrePage extends ConsumerWidget {
  const GenrePage({required this.genre, super.key});

  final String genre;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    appBar: isMobile ? null : const HeaderBar(),
    body: CustomScrollView(
      slivers: [
        if (isMobile) const SliverHeaderBar(),
        SliverPadding(
          padding: AppLayout.gridPadding.copyWith(bottom: A.smallSpacing),
          sliver: SliverToBoxAdapter(
            child: Row(
              spacing: A.smallSpacing,
              children: [
                IconButton(
                  tooltip: context.l10n.searchForRadioStationsWithGenreName,
                  onPressed: () => ref
                      .read(routerProvider)
                      .pushUnique(AppRoutes.radioTag(genre)),
                  icon: Icon(context.icons.radio),
                ),
                Expanded(
                  child: Text(
                    genre,
                    style: context.textTheme.titleLarge,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ),
        SliverPadding(
          padding: AppLayout.gridPadding,
          sliver: AlbumsView(
            albumIDs:
                ref.watch(albumIDsOfGenreManagerProvider(genre)).value ?? [],
          ),
        ),
      ],
    ),
  );
}
