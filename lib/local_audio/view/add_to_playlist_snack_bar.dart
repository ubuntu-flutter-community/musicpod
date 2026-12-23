import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/full_window_mode_manager.dart';
import '../../app/app_router.dart';
import '../../app/page_ids.dart';
import '../../extensions/build_context_x.dart';

void showAddedToPlaylistSnackBar({
  required BuildContext context,
  required String id,
}) {
  final container = ProviderScope.containerOf(context, listen: false);
  if (id == container.read(currentPageIdProvider)) {
    return;
  }

  ScaffoldMessenger.of(context).clearSnackBars();

  context.toast(
    Text(
      '${context.l10n.addedTo} ${id == PageIDs.likedAudios ? context.l10n.likedSongs : id}',
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    ),
    showCloseIcon: true,

    action: SnackBarAction(
      onPressed: () {
        container
            .read(fullWindowModeManagerProvider.notifier)
            .setFullWindowMode(false);
        final router = container.read(routerProvider);
        if (id == PageIDs.likedAudios) {
          router.go(AppRoutes.likedAudios);
        } else {
          router.pushUnique(AppRoutes.playlist(id));
        }
      },
      label: context.l10n.open,
    ),
  );
}
