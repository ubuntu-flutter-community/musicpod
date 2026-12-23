import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/full_window_mode_manager.dart';
import '../../cast/manager/cast_manager.dart';
import '../../cast/view/cast_button.dart';
import '../../common/data/audio.dart';
import '../../common/data/audio_type.dart';
import '../../common/theme/app_dimens.dart';
import '../../common/view/share_button.dart';
import '../../extensions/build_context_x.dart';
import '../../extensions/platform_x.dart';
import '../../extensions/theme_data_x.dart';
import '../../l10n/app_localizations.dart';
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

double get _bottomPlayerDefaultHeight => isMobile ? 72.0 : 90.0;

class BottomPlayer extends ConsumerWidget {
  const BottomPlayer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fullWindowMode = ref.watch(fullWindowModeManagerProvider);
    return _BottomPlayerContent(fullWindowMode: fullWindowMode);
  }
}

class _BottomPlayerContent extends ConsumerWidget {
  const _BottomPlayerContent({required this.fullWindowMode});

  final bool fullWindowMode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final audio = ref.watch(currentAudioManagerProvider);
    final isVideo = ref.watch(isVideoManagerProvider);

    final active = audio != null;

    final trackAndPlayer = audio == null
        ? <Widget>[]
        : [
            PlayerTrack(active: active, bottomPlayer: true),
            Flexible(
              child: _BottomPlayerRow(
                audio: audio,
                isVideo: isVideo,
                active: active,
                fullWindowMode: fullWindowMode,
                l10n: l10n,
              ),
            ),
          ];

    return AnimatedCrossFade(
      crossFadeState: audio == null || (isVideo && fullWindowMode)
          ? CrossFadeState.showFirst
          : CrossFadeState.showSecond,
      firstChild: const SizedBox.shrink(),
      duration: const Duration(milliseconds: 100),
      secondChild: SizedBox(
        height: _bottomPlayerDefaultHeight,
        child: Column(children: trackAndPlayer),
      ),
    );
  }
}

class _BottomPlayerRow extends StatefulWidget {
  const _BottomPlayerRow({
    required this.audio,
    required this.isVideo,
    required this.active,
    required this.fullWindowMode,
    required this.l10n,
  });

  final Audio? audio;
  final bool isVideo;
  final bool active;
  final bool fullWindowMode;
  final AppLocalizations l10n;

  @override
  State<_BottomPlayerRow> createState() => _BottomPlayerRowState();
}

class _BottomPlayerRowState extends State<_BottomPlayerRow> {
  bool? _lastCompact;
  bool? _lastVeryNarrow;
  double? _lastImageSize;
  ThemeData? _lastTheme;
  Widget? _cachedChild;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth <= A.masterDetailBreakPoint + 110;
        final veryNarrow = constraints.maxWidth < A.playerExplorerWidth;
        final verticalPadding = isMobile ? A.smallSpacing : A.mediumSpacing;
        final maxImageSize = isMobile
            ? _bottomPlayerDefaultHeight - A.defaultSpacing
            : _bottomPlayerDefaultHeight - A.bigSpacing;
        final imageSize = constraints.hasBoundedHeight
            ? (constraints.maxHeight - 2 * verticalPadding).clamp(
                0.0,
                maxImageSize,
              )
            : maxImageSize;
        if (_cachedChild != null &&
            _lastCompact == compact &&
            _lastVeryNarrow == veryNarrow &&
            _lastImageSize == imageSize &&
            _lastTheme == theme) {
          return _cachedChild!;
        }
        _lastCompact = compact;
        _lastVeryNarrow = veryNarrow;
        _lastImageSize = imageSize;
        _lastTheme = theme;
        _cachedChild = _buildContent(
          context,
          compact,
          veryNarrow,
          verticalPadding,
          imageSize,
        );
        return _cachedChild!;
      },
    );
  }

  @override
  void didUpdateWidget(covariant _BottomPlayerRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.audio != widget.audio ||
        oldWidget.isVideo != widget.isVideo ||
        oldWidget.active != widget.active ||
        oldWidget.fullWindowMode != widget.fullWindowMode ||
        oldWidget.l10n != widget.l10n) {
      _cachedChild = null;
    }
  }

  Widget _buildContent(
    BuildContext context,
    bool compactBottomPlayer,
    bool veryNarrow,
    double verticalPadding,
    double imageSize,
  ) {
    final audio = widget.audio;
    final isVideo = widget.isVideo;
    final active = widget.active;
    final fullWindowMode = widget.fullWindowMode;
    final l10n = widget.l10n;

    return Padding(
      padding: EdgeInsets.symmetric(vertical: verticalPadding),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Padding(
            padding: EdgeInsets.only(
              left: A.mediumSpacing,
              right: isMobile ? A.compactSpacing : A.largeSpacing,
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(A.tinySpacing),
              child: BottomPlayerImage(
                audio: audio,
                size: imageSize,
                isVideo: isVideo,
              ),
            ),
          ),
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
                if (!compactBottomPlayer) ...[
                  const SizedBox(width: A.mediumSpacing),
                  const BottomPlayerLikeAndStarButton(),
                ],
              ],
            ),
          ),
          if (!compactBottomPlayer)
            Expanded(flex: 6, child: PlayerMainControls(active: active)),
          if (!compactBottomPlayer)
            Flexible(
              flex: 4,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  StopButton(active: active),
                  if (audio?.audioType == AudioType.podcast)
                    const PlaybackRateButton(),
                  const PlayerPauseTimerButton(),
                  const CastButton(),
                  ShareButton(audio: audio, active: active),
                  if (!isMobile)
                    const VolumeSliderPopup()
                  else
                    Consumer(
                      builder: (context, ref, _) =>
                          ref.watch(
                            castManagerProvider.select((s) => s.isCasting),
                          )
                          ? const VolumeSliderPopup()
                          : const SizedBox.shrink(),
                    ),

                  Consumer(
                    builder: (context, ref, _) => IconButton(
                      isSelected: fullWindowMode,
                      color: fullWindowMode
                          ? context.theme.contrastyPrimary
                          : context.colorScheme.onSurface,
                      tooltip: audio == null || !audio.isRadio
                          ? l10n.queue
                          : l10n.hearingHistory,
                      icon: Icon(
                        audio == null || !audio.isRadio
                            ? context.icons.playlist
                            : context.icons.radioHistory,
                      ),
                      onPressed: () => ref
                          .read(fullWindowModeManagerProvider.notifier)
                          .toggleFullWindowMode(),
                    ),
                  ),
                ],
              ),
            )
          else if (veryNarrow) ...[
            StopButton(active: active),
            PlayButton(
              active: active,
              iconColor: context.colorScheme.onSurface,
            ),
          ] else ...[
            StopButton(active: active),
            const SizedBox(width: A.mediumSpacing),
            PlayerMainControls(
              active: active,
              mainAxisSize: MainAxisSize.min,
              avatarPlayButton: false,
              iconColor: context.colorScheme.onSurface,
            ),
          ],
          const SizedBox(width: A.smallSpacing),
        ],
      ),
    );
  }
}
