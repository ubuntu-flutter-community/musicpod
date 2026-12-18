import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/page_ids.dart';
import '../../app/routing_manager.dart';
import '../../common/theme/app_dimens.dart';
import '../../common/view/header_bar.dart';
import '../../common/view/icons.dart';
import '../../common/view/theme.dart';
import '../../common/view/ui_constants.dart';
import '../../extensions/build_context_x.dart';
import '../../radio/view/radio_tag_page.dart';
import '../manager/album_ids_of_genre_manager.dart';
import 'album_view.dart';

class GenrePage extends ConsumerWidget {
  const GenrePage({required this.genre, super.key});

  final String genre;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    appBar: const HeaderBar(),
    body: CustomScrollView(
      slivers: [
        SliverPadding(
          padding: kGridPadding.copyWith(bottom: A.smallSpacing),
          sliver: SliverToBoxAdapter(
            child: Row(
              spacing: A.smallSpacing,
              children: [
                IconButton(
                  tooltip: context.l10n.searchForRadioStationsWithGenreName,
                  onPressed: () => ref
                      .read(routingManagerProvider.notifier)
                      .push(
                        pageId: PageIDs.radioTag(genre),
                        builder: (_) => RadioTagPage(tag: genre),
                      ),
                  icon: Icon(Iconz.radio),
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
          padding: kGridPadding.copyWith(bottom: bottomPlayerPageGap),
          sliver: AlbumsView(
            albumIDs:
                ref.watch(albumIDsOfGenreManagerProvider(genre)).value ?? [],
          ),
        ),
      ],
    ),
  );
}
