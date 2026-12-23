import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yaru/yaru.dart'
    hide YaruColorExtension, YaruColorSchemeExtension;

import '../../app/page_ids.dart';
import '../../app/routing_manager.dart';
import '../../common/view/no_search_result_page.dart';
import '../../common/view/round_image_container.dart';
import '../../common/theme/app_dimens.dart';
import '../../extensions/build_context_x.dart';
import '../../extensions/color_x.dart';
import '../manager/radio_fav_tag_manager.dart';
import 'open_radio_discover_page_button.dart';
import 'radio_tag_page.dart';

import '../../common/theme/app_colors.dart';
import '../../common/theme/app_layout.dart';

class FavoriteRadioTagsGrid extends ConsumerWidget {
  const FavoriteRadioTagsGrid({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favTags = ref.watch(radioFavTagManagerProvider).value ?? {};
    final favTagsLength = favTags.length;

    if (favTagsLength == 0) {
      return SliverNoSearchResultPage(
        message: Column(
          children: [
            Text(context.l10n.noStarredTags),
            const SizedBox(height: A.largeSpacing),
            const OpenRadioSearchButton(),
          ],
        ),
      );
    }

    return SliverGrid.builder(
      gridDelegate: AppLayout.diskGridDelegate,
      itemCount: favTagsLength,
      itemBuilder: (context, index) {
        final text = favTags.elementAt(index);
        final color = AppColors.alphabetColor(text).scale(saturation: -0.2);
        final textColor = color.contrastColor;
        final tag = favTags.elementAt(index);
        return YaruSelectableContainer(
          selected: false,
          onTap: () => ref
              .read(routingManagerProvider.notifier)
              .push(
                pageId: PageIDs.radioTag(tag),
                builder: (_) => RadioTagPage(tag: tag),
              ),
          borderRadius: BorderRadius.circular(300),
          child: Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: double.infinity,
                height: double.infinity,
                child: RoundImageContainer(
                  images: const [],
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
