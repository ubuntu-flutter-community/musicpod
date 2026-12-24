import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/full_window_mode_manager.dart';
import '../../cast/manager/cast_manager.dart';
import '../../cast/view/cast_button.dart';
import '../../common/data/audio_type.dart';
import '../../common/theme/app_dimens.dart';
import '../../common/view/share_button.dart';
import '../../extensions/build_context_x.dart';
import '../../extensions/platform_x.dart';
import '../../extensions/theme_data_x.dart';
import '../manager/current_audio_manager.dart';
import '../manager/is_video_manager.dart';
import 'bottom_player_image.dart';
import 'bottom_player_like_and_star_button.dart';
import 'play_button.dart';
import 'playback_rate_button.dart';
import 'player_main_controls.dart';
import 'player_pause_timer_button.dart';
import 'player_title_and_artist.dart';
import 'player_track.dart';
import 'player_view.dart';
import 'stop_button.dart';
import 'volume_popup.dart';

class BottomPlayer extends ConsumerWidget {
  const BottomPlayer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hasAudio = ref.watch(
      currentAudioManagerProvider.select((audio) => audio != null),
    );
    final isVideo = ref.watch(isVideoManagerProvider);
    final fullWindowMode = ref.watch(fullWindowModeManagerProvider);
    final height = context.compactBottomPlayer
        ? A.mobileBottomPlayerHeight
        : A.desktopBottomPlayerHeight;

    return AnimatedCrossFade(
      crossFadeState: !hasAudio || (isVideo && fullWindowMode)
          ? CrossFadeState.showFirst
          : CrossFadeState.showSecond,
      firstChild: const SizedBox.shrink(),
      duration: const Duration(milliseconds: 100),
      secondChild: SizedBox(
        height: height,
        child: Column(
          children: hasAudio
              ? const [
                  PlayerTrack(active: true, bottomPlayer: true),
                  Flexible(child: _BottomPlayerRow()),
                ]
              : const [],
        ),
      ),
    );
  }
}

class _BottomPlayerRow extends StatelessWidget {
  const _BottomPlayerRow();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth <= A.compactBottomPlayerBreakPoint;
        final veryNarrow = constraints.maxWidth < A.playerExplorerWidth;
        final height = compact
            ? A.mobileBottomPlayerHeight
            : A.desktopBottomPlayerHeight;
        final verticalPadding = compact ? A.smallSpacing : A.mediumSpacing;
        final maxImageSize = compact
            ? height - A.defaultSpacing
            : height - A.bigSpacing;
        final imageSize = constraints.hasBoundedHeight
            ? (constraints.maxHeight - 2 * verticalPadding).clamp(
                0.0,
                maxImageSize,
              )
            : maxImageSize;

        return Padding(
          padding: EdgeInsets.symmetric(vertical: verticalPadding),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _BottomPlayerLeadingImage(imageSize: imageSize, compact: compact),
              Expanded(
                flex: 4,
                child: Row(
                  children: [
                    const Flexible(
                      flex: 5,
                      child: PlayerTitleAndArtist(
                        playerPosition: PlayerPosition.bottom,
                      ),
                    ),
                    if (!compact) ...const [
                      SizedBox(width: A.mediumSpacing),
                      BottomPlayerLikeAndStarButton(),
                    ],
                  ],
                ),
              ),
              if (!compact) ...const [
                Expanded(flex: 6, child: PlayerMainControls(active: true)),
                Flexible(flex: 4, child: _BottomPlayerFullControls()),
              ] else
                _BottomPlayerCompactControls(veryNarrow: veryNarrow),
              const SizedBox(width: A.smallSpacing),
            ],
          ),
        );
      },
    );
  }
}

class _BottomPlayerLeadingImage extends ConsumerWidget {
  const _BottomPlayerLeadingImage({
    required this.imageSize,
    required this.compact,
  });

  final double imageSize;
  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final audio = ref.watch(currentAudioManagerProvider);
    final isVideo = ref.watch(isVideoManagerProvider);

    return Padding(
      padding: EdgeInsets.only(
        left: A.mediumSpacing,
        right: compact ? A.compactSpacing : A.largeSpacing,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(A.tinySpacing),
        child: BottomPlayerImage(
          audio: audio,
          size: imageSize,
          isVideo: isVideo,
        ),
      ),
    );
  }
}

class _BottomPlayerFullControls extends ConsumerWidget {
  const _BottomPlayerFullControls();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final audio = ref.watch(currentAudioManagerProvider);

    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        const StopButton(active: true),
        if (audio?.audioType == AudioType.podcast) const PlaybackRateButton(),
        const PlayerPauseTimerButton(),
        const CastButton(),
        ShareButton(audio: audio, active: true),
        const _BottomPlayerVolumeButton(),
        const _BottomPlayerQueueButton(),
      ],
    );
  }
}

class _BottomPlayerCompactControls extends StatelessWidget {
  const _BottomPlayerCompactControls({required this.veryNarrow});

  final bool veryNarrow;

  @override
  Widget build(BuildContext context) {
    final iconColor = context.colorScheme.onSurface;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const CastButton(),
        if (veryNarrow)
          PlayButton(active: true, iconColor: iconColor)
        else ...[
          const StopButton(active: true),
          const SizedBox(width: A.mediumSpacing),
          PlayerMainControls(
            active: true,
            mainAxisSize: MainAxisSize.min,
            avatarPlayButton: false,
            iconColor: iconColor,
          ),
        ],
      ],
    );
  }
}

class _BottomPlayerVolumeButton extends ConsumerWidget {
  const _BottomPlayerVolumeButton();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!isMobile) {
      return const VolumeSliderPopup();
    }
    final isCasting = ref.watch(castManagerProvider.select((s) => s.isCasting));
    return isCasting ? const VolumeSliderPopup() : const SizedBox.shrink();
  }
}

class _BottomPlayerQueueButton extends ConsumerWidget {
  const _BottomPlayerQueueButton();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fullWindowMode = ref.watch(fullWindowModeManagerProvider);
    final isRadio = ref.watch(
      currentAudioManagerProvider.select((audio) => audio?.isRadio ?? false),
    );
    final l10n = context.l10n;

    return IconButton(
      isSelected: fullWindowMode,
      color: fullWindowMode
          ? context.theme.contrastyPrimary
          : context.colorScheme.onSurface,
      tooltip: isRadio ? l10n.hearingHistory : l10n.queue,
      icon: Icon(isRadio ? context.icons.radioHistory : context.icons.playlist),
      onPressed: () => ref
          .read(fullWindowModeManagerProvider.notifier)
          .toggleFullWindowMode(),
    );
  }
}
