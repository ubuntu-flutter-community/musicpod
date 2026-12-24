import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:media_kit_video/media_kit_video.dart';

import '../../app/full_window_mode_manager.dart';
import '../../cast/manager/cast_manager.dart';
import '../../cast/view/cast_button.dart';
import '../../common/data/audio_type.dart';
import '../../common/theme/app_dimens.dart';
import '../../extensions/build_context_x.dart';
import '../../extensions/platform_x.dart';
import '../manager/current_audio_manager.dart';
import 'playback_rate_button.dart';
import 'player_pause_timer_button.dart';
import 'stop_button.dart';
import 'volume_popup.dart';

class FullWindowPlayerTopControls extends ConsumerWidget {
  const FullWindowPlayerTopControls({
    super.key,
    required this.iconColor,
    this.padding,
    this.video = false,
  });

  final Color iconColor;
  final EdgeInsetsGeometry? padding;
  final bool video;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final audio = ref.watch(currentAudioManagerProvider);
    final isCasting = ref.watch(castManagerProvider.select((s) => s.isCasting));

    final isFullScreen = isFullscreen(context);

    return Padding(
      padding:
          padding ??
          EdgeInsets.only(right: isMacOS ? A.smallestSpacing : A.mediumSpacing),
      child: Wrap(
        alignment: WrapAlignment.end,
        spacing: A.smallestSpacing,
        children: [
          if (audio?.audioType == AudioType.podcast && video)
            PlaybackRateButton(color: iconColor),
          if ((video && !isMobile) || (isMobile && isCasting))
            VolumeSliderPopup(color: iconColor),
          if (video) PlayerPauseTimerButton(iconColor: iconColor),
          if (context.compactBottomPlayer || isMobile || video)
            StopButton(active: audio != null, color: iconColor),
          CastButton(color: iconColor),
          if (!isFullScreen)
            IconButton(
              tooltip: context.l10n.leaveFullWindow,
              icon: Icon(context.icons.fullWindowExit, color: iconColor),
              onPressed: () => ref
                  .read(fullWindowModeManagerProvider.notifier)
                  .setFullWindowMode(false),
            ),
        ],
      ),
    );
  }
}
