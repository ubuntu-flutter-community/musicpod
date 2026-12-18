import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../common/theme/app_dimens.dart';
import '../../common/view/icons.dart';
import '../../common/view/theme.dart';
import '../../extensions/build_context_x.dart';
import '../../extensions/theme_data_x.dart';
import '../page_ids.dart';
import '../routing_manager.dart';

class MobileNavigationBar extends ConsumerWidget {
  const MobileNavigationBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final selectedPageId = ref.watch(routingManagerProvider);
    final routing = ref.read(routingManagerProvider.notifier);
    final selectedColor = context.theme.contrastyPrimary;
    final unselectedColor = context.colorScheme.onSurfaceVariant;
    final navButtonStyle = ButtonStyle(
      backgroundColor: const WidgetStatePropertyAll(Colors.transparent),
      iconColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? selectedColor
            : unselectedColor,
      ),
    );

    final sizedBox = SizedBox(
      height:
          navigationBarHeight -
          (context.isAndroidGestureNavigationEnabled ? 0 : A.smallSpacing),
      child: Padding(
        padding: context.isAndroidGestureNavigationEnabled
            ? const EdgeInsets.only(bottom: A.compactSpacing)
            : const EdgeInsets.symmetric(vertical: A.smallSpacing),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            IconButton(
              style: navButtonStyle,
              isSelected: selectedPageId == PageIDs.discover,
              selectedIcon: Icon(Iconz.explore, semanticLabel: l10n.discover),
              icon: Icon(Iconz.explore, semanticLabel: l10n.discover),
              tooltip: l10n.discover,
              onPressed: () => routing.push(pageId: PageIDs.discover),
            ),
            IconButton(
              style: navButtonStyle,
              isSelected: selectedPageId == PageIDs.localAudio,
              selectedIcon: Icon(
                Iconz.localAudioFilled,
                semanticLabel: l10n.local,
              ),
              icon: Icon(Iconz.localAudio, semanticLabel: l10n.local),
              tooltip: l10n.local,
              onPressed: () => routing.push(pageId: PageIDs.localAudio),
            ),
            IconButton(
              style: navButtonStyle,
              isSelected: selectedPageId == PageIDs.radio,
              selectedIcon: Icon(Iconz.radioFilled, semanticLabel: l10n.radio),
              icon: Icon(Iconz.radio, semanticLabel: l10n.radio),
              tooltip: l10n.radio,
              onPressed: () => routing.push(pageId: PageIDs.radio),
            ),
            IconButton(
              style: navButtonStyle,
              isSelected: selectedPageId == PageIDs.podcasts,
              selectedIcon: Icon(
                Iconz.podcastFilled,
                semanticLabel: l10n.podcasts,
              ),
              icon: Icon(Iconz.podcast, semanticLabel: l10n.podcasts),
              tooltip: l10n.podcasts,
              onPressed: () => routing.push(pageId: PageIDs.podcasts),
            ),
            IconButton(
              style: navButtonStyle,
              isSelected: selectedPageId == PageIDs.settings,
              selectedIcon: Icon(
                Iconz.settingsFilled,
                semanticLabel: l10n.settings,
              ),
              icon: Icon(Iconz.settings, semanticLabel: l10n.settings),
              tooltip: l10n.settings,
              onPressed: () => routing.push(pageId: PageIDs.settings),
            ),
          ],
        ),
      ),
    );

    if (context.isAndroidGestureNavigationEnabled) {
      return sizedBox;
    }

    return SafeArea(child: sizedBox);
  }
}
