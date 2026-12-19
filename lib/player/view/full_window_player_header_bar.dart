import 'package:flutter/material.dart';

import '../../common/view/header_bar.dart';
import '../../extensions/build_context_x.dart';
import 'full_window_player_top_controls.dart';

class FullWindowPlayerHeaderBar extends StatelessWidget {
  const FullWindowPlayerHeaderBar({
    super.key,
    required this.isVideo,
    this.transparentBackground = false,
  });

  final bool isVideo;
  final bool transparentBackground;

  @override
  Widget build(BuildContext context) {
    return HeaderBar(
      heroTag: 'fullWindowPlayerHeaderBar',
      includeBackButton: false,
      includeSidebarButton: false,
      showSearchBar: false,
      title: const Text('', maxLines: 1, overflow: TextOverflow.ellipsis),
      foregroundColor: isVideo ? Colors.white : null,
      backgroundColor: isVideo && !transparentBackground
          ? Colors.black
          : Colors.transparent,
      actions: [
        FullWindowPlayerTopControls(
          iconColor: isVideo ? Colors.white : context.colorScheme.onSurface,
          video: isVideo,
        ),
      ],
    );
  }
}
