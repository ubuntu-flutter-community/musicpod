import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../extensions/build_context_x.dart';
import '../../player/manager/current_audio_manager.dart';
import '../../player/view/bottom_player.dart';
import '../full_window_mode_manager.dart';

class MobileBottomBar extends ConsumerWidget {
  const MobileBottomBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hasAudio = ref.watch(
      currentAudioManagerProvider.select((audio) => audio != null),
    );
    if (!hasAudio) return const SizedBox.shrink();

    return SizedBox(
      width: context.mediaQuerySize.width,
      child: RepaintBoundary(
        child: Material(
          color: context.theme.cardColor,
          child: SafeArea(
            top: false,
            child: GestureDetector(
              onVerticalDragEnd: (details) {
                if (details.primaryVelocity != null &&
                    details.primaryVelocity! < 150) {
                  ref
                      .read(fullWindowModeManagerProvider.notifier)
                      .setFullWindowMode(true);
                }
              },
              child: const BottomPlayer(),
            ),
          ),
        ),
      ),
    );
  }
}
