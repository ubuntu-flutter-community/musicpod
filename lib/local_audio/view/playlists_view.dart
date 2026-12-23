import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yaru/yaru.dart'
    hide YaruColorExtension, YaruColorSchemeExtension;

import '../../app/page_ids.dart';
import '../../app/routing_manager.dart';
import '../../common/view/round_image_container.dart';
import '../../custom_content/view/custom_playlists_section.dart';
import '../../extensions/build_context_x.dart';
import '../../extensions/color_scheme_x.dart';
import '../../extensions/color_x.dart';
import 'playlist_page.dart';

import '../../common/theme/app_colors.dart';
import '../../common/theme/app_layout.dart';

class PlaylistsView extends ConsumerWidget {
  const PlaylistsView({
    super.key,
    this.noResultMessage,
    this.noResultIcon,
    required this.playlists,
    this.take,
  });

  final List<String>? playlists;
  final Widget? noResultMessage, noResultIcon;
  final int? take;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lists = [
      PageIDs.customContent,
      PageIDs.likedAudios,
      ...(take != null ? playlists!.take(take!).toList() : playlists ?? []),
    ];

    return SliverGrid.builder(
      itemCount: lists.length,
      gridDelegate: AppLayout.diskGridDelegate,
      itemBuilder: (context, index) {
        final id = lists.elementAt(index);
        final yaruSelectableContainer = YaruSelectableContainer(
          selected: false,
          onTap: () => id == PageIDs.customContent
              ? context.dialog(
                  (context) => AlertDialog(
                    titlePadding: EdgeInsets.zero,
                    title: YaruDialogTitleBar(
                      title: Text(context.l10n.createNewPlaylist),
                      backgroundColor: Colors.transparent,
                      border: BorderSide.none,
                    ),
                    content: const SizedBox.square(
                      dimension: 450,
                      child: CustomPlaylistsSection(shownInDialog: true),
                    ),
                  ),
                )
              : ref
                    .read(routingManagerProvider.notifier)
                    .push(
                      builder: (_) => PlaylistPage(pageId: id),
                      pageId: id,
                    ),
          borderRadius: BorderRadius.circular(300),
          child: Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: double.infinity,
                height: double.infinity,
                child: id == PageIDs.customContent
                    ? Container(
                        decoration: BoxDecoration(
                          color: context.colorScheme.surface.scale(
                            lightness: context.colorScheme.isDark ? 0.1 : -0.1,
                          ),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(context.icons.plus),
                      )
                    : id == PageIDs.likedAudios
                    ? Container(
                        decoration: BoxDecoration(
                          color: context.colorScheme.primary.withValues(
                            alpha: 0.3,
                          ),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(context.icons.heart),
                      )
                    : RoundImageContainer(images: [], fallBackText: id),
              ),
              if (id != PageIDs.customContent && id != PageIDs.likedAudios)
                RoundImageContainerVignette(
                  text: id,
                  backgroundColor: Colors.transparent,
                  textColor: AppColors.alphabetColor(
                    id,
                  ).scale(saturation: -0.2).contrastColor,
                ),
            ],
          ),
        );

        if (id == PageIDs.customContent || id == PageIDs.likedAudios) {
          return Tooltip(
            message: id == PageIDs.customContent
                ? context.l10n.createNewPlaylist
                : id == PageIDs.likedAudios
                ? context.l10n.likedSongs
                : id,
            child: yaruSelectableContainer,
          );
        }

        return yaruSelectableContainer;
      },
    );
  }
}
