import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../common/theme/app_dimens.dart';
import '../../extensions/build_context_x.dart';
import '../../extensions/platform_x.dart';
import '../manager/current_audio_manager.dart';
import '../manager/is_video_manager.dart';
import 'full_window_player_body.dart';
import 'full_window_player_header_bar.dart';
import 'full_window_video_player.dart';
import 'mobile_landscape_player.dart';
import 'player_view.dart';

class FullWindowPlayer extends ConsumerWidget {
  const FullWindowPlayer({super.key, required this.playerPosition});

  final PlayerPosition playerPosition;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final audio = ref.watch(currentAudioManagerProvider);
    final isVideo = ref.watch(isVideoManagerProvider);
    final active = audio != null;

    if (!isVideo && isMobile && !context.isPortrait) {
      return MobileLandscapePlayer(active: active);
    }

    final Widget body;
    if (isVideo) {
      body = isLinux
          // Note: for some reason the video widget crashes if we use the built in controls, so we replicate this with a stack
          ? LinuxFullWindowVideoPlayer(
              iconColor: Colors.white,
              active: active,
              playerPosition: playerPosition,
            )
          : FullWindowVideoPlayer(
              playerPosition: playerPosition,
              audio: audio,
              controlsActive: active,
            );
    } else {
      body = FullWindowPlayerBody(active: active);
    }

    return Column(
      spacing: isVideo || isMobile ? 0 : A.mediumSpacing,
      children: [
        FullWindowPlayerHeaderBar(isVideo: isVideo),
        Expanded(child: body),
      ],
    );
  }
}
