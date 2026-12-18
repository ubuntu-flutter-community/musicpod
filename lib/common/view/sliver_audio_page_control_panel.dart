import 'package:flutter/material.dart';

import '../../extensions/build_context_x.dart';
import '../theme/app_dimens.dart';
import 'sliver_app_bar_bottom_space.dart';

class SliverAudioPageControlPanel extends StatelessWidget {
  const SliverAudioPageControlPanel({
    super.key,
    required this.controlPanel,
    this.onStretchTrigger,
    this.backgroundColor,
  });

  final Widget controlPanel;
  final Future<void> Function()? onStretchTrigger;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    return SliverAppBar(
      shape: const RoundedRectangleBorder(side: BorderSide.none),
      elevation: 0,
      backgroundColor: backgroundColor ?? context.theme.scaffoldBackgroundColor,
      automaticallyImplyLeading: false,
      pinned: true,
      centerTitle: true,
      titleSpacing: 0,
      toolbarHeight: 70,
      title: Padding(
        padding: const EdgeInsets.symmetric(horizontal: A.compactSpacing),
        child: controlPanel,
      ),
      bottom: const SliverAppBarBottomSpace(),
      onStretchTrigger: onStretchTrigger,
    );
  }
}
