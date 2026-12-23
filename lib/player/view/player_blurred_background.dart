import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../local_audio/view/local_cover.dart';
import '../manager/current_audio_manager.dart';
import 'player_fall_back_image.dart';
import 'player_remote_source_image.dart';

import '../../common/theme/app_layout.dart';

class PlayerBlurredBackground extends ConsumerWidget {
  const PlayerBlurredBackground({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final audio = ref.watch(currentAudioManagerProvider);
    final size = AppLayout.audioCardDimension;

    final fallBackImage = PlayerFallBackImage(
      noIcon: true,
      audioType: audio?.audioType,
      height: size,
      width: size,
    );

    final Widget image;
    if (audio?.canHaveLocalCover == true) {
      image = LocalCover(
        key: ValueKey(audio!.albumDbId!),
        albumId: audio.albumDbId!,
        dimension: size,
        fit: BoxFit.cover,
        fallback: fallBackImage,
      );
    } else {
      image = PlayerRemoteSourceImage(
        height: size,
        width: size,
        fit: BoxFit.cover,
        fallBackIcon: fallBackImage,
        errorIcon: fallBackImage,
      );
    }

    return RepaintBoundary(
      child: ClipRect(
        child: Stack(
          fit: StackFit.expand,
          children: [
            ImageFiltered(
              imageFilter: ImageFilter.blur(
                sigmaX: 32,
                sigmaY: 32,
                tileMode: TileMode.clamp,
              ),
              child: FittedBox(
                fit: BoxFit.cover,
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: image,
                ),
              ),
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.38),
                    Colors.black.withValues(alpha: 0.42),
                    Colors.black.withValues(alpha: 0.58),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
