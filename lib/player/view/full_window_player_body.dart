import 'package:flutter/material.dart';

import '../../common/theme/app_dimens.dart';
import '../../extensions/build_context_x.dart';
import '../../extensions/platform_x.dart';
import 'full_window_player_image.dart';
import 'player_explorer.dart';
import 'player_main_controls.dart';
import 'player_title_and_artist.dart';
import 'player_track.dart';
import 'player_view.dart';

class FullWindowPlayerBody extends StatelessWidget {
  const FullWindowPlayerBody({super.key, required this.active});

  final bool active;

  @override
  Widget build(BuildContext context) {
    final mediaQuerySize = context.mediaQuerySize;

    final playerWithSidePanel =
        mediaQuerySize.width > 2 * A.playerExplorerWidth;

    return playerWithSidePanel
        ? Padding(
            padding: const EdgeInsets.only(bottom: 3 * A.largeSpacing),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(
                  width: A.playerExplorerWidth,
                  child: Column(
                    spacing: A.largeSpacing,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      FullWindowPlayerImage(),
                      PlayerTitleAndArtist(
                        playerPosition: PlayerPosition.fullWindow,
                      ),
                    ],
                  ),
                ),
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: A.playerExplorerWidth,
                    maxHeight:
                        mediaQuerySize.height - 0.3 * mediaQuerySize.height,
                  ),
                  child: PlayerExplorer(
                    selectedColor: context.colorScheme.onSurface,
                  ),
                ),
              ],
            ),
          )
        : Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Expanded(
                child: PlayerExplorer(
                  selectedColor: context.colorScheme.onSurface,
                  firstChild: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      spacing: A.largeSpacing,
                      children: [
                        FullWindowPlayerImage(
                          dimension: isMobile
                              ? A.fullWindowPlayerImageSize + 45
                              : null,
                        ),
                        if (!isMobile)
                          const PlayerTitleAndArtist(
                            playerPosition: PlayerPosition.fullWindow,
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              if (isMobile) ...[
                const Padding(
                  padding: EdgeInsets.only(
                    bottom: 1 * A.largeSpacing,
                    left: 2 * A.largeSpacing,
                    right: 2 * A.largeSpacing,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: PlayerTitleAndArtist(
                          playerPosition: PlayerPosition.fullWindow,
                        ),
                      ),
                    ],
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.only(
                    bottom: 3 * A.largeSpacing,
                    left: 2 * A.largeSpacing,
                    right: 2 * A.largeSpacing,
                  ),
                  child: const PlayerTrack(),
                ),
                PlayerMainControls(active: active),
                const SizedBox(height: 3 * A.largeSpacing),
              ],
            ],
          );
  }
}
