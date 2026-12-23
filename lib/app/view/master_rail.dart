import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../common/theme/app_dimens.dart';
import '../../player/view/player_main_controls.dart';
import '../page_ids.dart';
import '../routing_manager.dart';
import 'create_master_items.dart';
import '../../extensions/build_context_x.dart';

class MasterRail extends ConsumerWidget {
  const MasterRail({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedPageId = ref.watch(routingManagerProvider);

    final destinations = permanentMasterItems
        .map(
          (e) => NavigationRailDestination(
            icon: e.pageId == PageIDs.likedAudios
                ? Icon(context.icons.heart)
                : e.iconBuilder(false),
            label: e.titleBuilder(context),
            selectedIcon: e.pageId == PageIDs.likedAudios
                ? Icon(context.icons.heartFilled)
                : e.iconBuilder(true),
            padding: const EdgeInsets.symmetric(vertical: A.smallestSpacing),
          ),
        )
        .toList();

    final selectedItem = permanentMasterItems.firstWhereOrNull(
      (e) => e.pageId == selectedPageId,
    );

    return NavigationRail(
      scrollable: true,
      extended: true,
      minExtendedWidth: 180,
      onDestinationSelected: (index) => ref
          .read(routingManagerProvider.notifier)
          .push(pageId: permanentMasterItems.elementAt(index).pageId),
      destinations: destinations,
      selectedIndex: selectedItem == null
          ? 0
          : permanentMasterItems.toList().indexOf(selectedItem),
      trailingAtBottom: true,
      trailing: const Material(
        color: Colors.transparent,
        child: PlayerCompactControls(
          mainAxisAlignment: MainAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
        ),
      ),
    );
  }
}
