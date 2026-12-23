import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yaru/yaru.dart'
    hide YaruColorExtension, YaruColorSchemeExtension;

import '../../app/routing_manager.dart';
import '../../common/view/no_search_result_page.dart';
import '../../common/view/round_image_container.dart';
import '../../common/view/sliver_fill_remaining_progress.dart';
import '../../common/theme/app_layout.dart';
import '../../extensions/color_x.dart';
import 'genre_page.dart';

import '../../common/theme/app_colors.dart';

class GenresView extends ConsumerWidget {
  const GenresView({
    super.key,
    this.genres,
    this.noResultMessage,
    this.noResultIcon,
  });

  final List<String>? genres;
  final Widget? noResultMessage, noResultIcon;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (genres == null) {
      return const SliverFillRemainingProgress();
    }

    if (genres!.isEmpty) {
      return SliverNoSearchResultPage(
        icon: noResultIcon,
        message: noResultMessage,
      );
    }
    return SliverGrid.builder(
      itemCount: genres!.length,
      gridDelegate: AppLayout.diskGridDelegate,
      itemBuilder: (context, index) {
        final text = genres!.elementAt(index);
        final color = AppColors.alphabetColor(text).scale(saturation: -0.2);
        final textColor = color.contrastColor;
        return YaruSelectableContainer(
          selected: false,
          onTap: () => ref
              .read(routingManagerProvider.notifier)
              .push(
                builder: (_) => GenrePage(genre: text),
                pageId: text,
              ),
          borderRadius: BorderRadius.circular(300),
          child: Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: double.infinity,
                height: double.infinity,
                child: RoundImageContainer(
                  images: [],
                  fallBackText: text,
                  backgroundColor: color,
                ),
              ),
              RoundImageContainerVignette(
                text: text,
                backgroundColor: Colors.transparent,
                textColor: textColor,
              ),
            ],
          ),
        );
      },
    );
  }
}
