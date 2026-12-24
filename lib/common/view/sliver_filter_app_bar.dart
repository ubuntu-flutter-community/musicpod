import 'package:flutter/material.dart';

import '../../extensions/build_context_x.dart';
import '../../extensions/platform_x.dart';

class SliverFilterAppBar extends StatelessWidget {
  const SliverFilterAppBar({
    super.key,
    this.onStretchTrigger,
    required this.title,
    required this.padding,
    this.actions,
  });

  final Future<void> Function()? onStretchTrigger;
  final Widget title;
  final EdgeInsets padding;
  final List<Widget>? actions;

  @override
  Widget build(BuildContext context) {
    return SliverPadding(
      padding: padding,
      sliver: SliverAppBar(
        primary: false,
        shape: const RoundedRectangleBorder(side: BorderSide.none),
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        backgroundColor: context.theme.scaffoldBackgroundColor,
        automaticallyImplyLeading: false,
        pinned: isDesktop,
        centerTitle: true,
        titleSpacing: 0,
        stretch: true,
        title: title,
        onStretchTrigger: onStretchTrigger,
        actions: actions ?? [Container()],
      ),
    );
  }
}
