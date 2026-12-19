import 'package:flutter/material.dart';

import '../../common/theme/app_dimens.dart';
import '../../extensions/build_context_x.dart';
import 'full_window_player_header_bar.dart';
import 'full_window_player_image.dart';
import 'player_blurred_background.dart';
import 'player_main_controls.dart';
import 'player_title_and_artist.dart';
import 'player_track.dart';
import 'player_view.dart';

class MobileLandscapePlayer extends StatelessWidget {
  const MobileLandscapePlayer({super.key, required this.active});

  final bool active;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;

    return Theme(
      data: theme.copyWith(
        colorScheme: theme.colorScheme.copyWith(onSurface: Colors.white),
        iconTheme: theme.iconTheme.copyWith(color: Colors.white),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          const PlayerBlurredBackground(),
          Column(
            children: [
              const FullWindowPlayerHeaderBar(
                isVideo: true,
                transparentBackground: true,
              ),
              Expanded(
                child: SafeArea(
                  top: false,
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final imageSize = (constraints.maxHeight - A.bigSpacing)
                          .clamp(120.0, 220.0);

                      return Padding(
                        padding: const EdgeInsets.only(
                          left: A.extraBigSpacing,
                          right: A.extraBigSpacing,
                          bottom: A.defaultSpacing,
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            FullWindowPlayerImage(
                              dimension: imageSize,
                              fit: BoxFit.cover,
                            ),
                            const SizedBox(width: A.extraBigSpacing),
                            Expanded(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const PlayerTitleAndArtist(
                                    playerPosition: PlayerPosition.fullWindow,
                                  ),
                                  const SizedBox(height: A.defaultSpacing),
                                  PlayerTrack(active: active),
                                  const SizedBox(height: A.compactSpacing),
                                  Center(
                                    child: PlayerMainControls(
                                      active: active,
                                      iconColor: Colors.white,
                                      avatarColor: Colors.white.withValues(
                                        alpha: 0.16,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
