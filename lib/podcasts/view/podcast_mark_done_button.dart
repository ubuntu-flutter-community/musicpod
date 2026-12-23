import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../common/data/audio.dart';
import '../../common/theme/app_colors.dart';
import '../../common/theme/app_dimens.dart';
import '../../extensions/build_context_x.dart';
import '../../player/manager/audio_progress_manager.dart';
import '../../player/manager/current_audio_manager.dart';
import 'podcast_icon_button_progress.dart';
import 'podcast_replay_button.dart';

class EpisodeMarkDoneButton extends ConsumerWidget {
  const EpisodeMarkDoneButton({super.key, required this.episode});

  final Audio episode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isPlaying = ref.watch(
      currentAudioManagerProvider.select((audio) => audio == episode),
    );

    final lastPosition = ref.watch(
      audioProgressManagerProvider.select(
        (s) => episode.url != null ? s.lastPositions[episode.url] : null,
      ),
    );
    final isRunning = ref.watch(
      audioProgressManagerProvider.select((s) => s.isToggling),
    );
    final isCompleted =
        episode.durationMs != null &&
        lastPosition?.inMilliseconds == episode.durationMs!.toInt();
    final hasPartialProgress =
        lastPosition != null && lastPosition > Duration.zero && !isCompleted;
    final canToggle =
        !isRunning &&
        episode.url != null &&
        (isCompleted || episode.durationMs != null);

    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: A.smallestSpacing,
      children: [
        if (hasPartialProgress)
          PodcastEpisodeResetProgressButton(audio: episode),
        Stack(
          alignment: Alignment.center,
          children: [
            IconButton(
              tooltip: isCompleted
                  ? context.l10n.replayEpisode
                  : episode.durationMs == null
                  ? context.l10n.podcastDoesNotSendEpisodeDuration
                  : context.l10n.markEpisodeAsDone,
              isSelected: isCompleted,
              onPressed: !canToggle
                  ? null
                  : () => ref
                        .read(audioProgressManagerProvider.notifier)
                        .toggleAudiosProgress(
                          audios: [episode],
                          markComplete: !isCompleted,
                        ),
              icon: Icon(
                context.icons.markAllRead,
                color: isCompleted && !isPlaying ? AppColors.success : null,
              ),
            ),
            if (isRunning) const PodcastIconButtonProgress(),
          ],
        ),
      ],
    );
  }
}
