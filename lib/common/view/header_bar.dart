import 'package:flutter/material.dart';
import 'package:yaru/yaru.dart';

import '../../extensions/build_context_x.dart';
import '../../extensions/platform_x.dart';
import '../../search/view/musicpod_search_bar.dart';
import '../theme/app_dimens.dart';
import 'global_keys.dart';
import 'icons.dart';
import 'nav_back_button.dart';

class HeaderBar extends StatelessWidget implements PreferredSizeWidget {
  const HeaderBar({
    super.key,
    this.title,
    this.actions,
    this.style = YaruTitleBarStyle.normal,
    this.titleSpacing = 0,
    this.backgroundColor,
    this.foregroundColor,
    this.includeBackButton = true,
    this.includeSidebarButton = true,
    this.leading,
    this.heroTag,
    this.hideOnMobile = false,
    this.showSearchBar = true,
  });

  final Widget? title;
  final List<Widget>? actions;
  final YaruTitleBarStyle style;
  final double? titleSpacing;
  final Color? foregroundColor;
  final Color? backgroundColor;
  final bool includeBackButton;
  final bool includeSidebarButton;
  final Widget? leading;
  final Object? heroTag;
  final bool hideOnMobile;
  final bool showSearchBar;

  @override
  Widget build(BuildContext context) {
    final showMasterPanel = context.showMasterPanel;
    final showSidebarButton =
        !isMobile &&
        includeSidebarButton &&
        !showMasterPanel &&
        masterScaffoldKey.currentState?.isDrawerOpen == false;
    final canPop = ModalRoute.of(context)?.canPop == true;
    final showBackButton = (isMobile || includeBackButton) && canPop;

    final Widget? defaultLeading = showSidebarButton
        ? const SidebarButton()
        : showBackButton
        ? const NavBackButton()
        : isMobile
        ? const SizedBox(width: 60)
        : null;

    final effectiveTitle =
        title ?? (showSearchBar ? const MusicPodSearchBar() : const Text(''));

    if (isMobile) {
      if (hideOnMobile) {
        return SizedBox(height: context.isPortrait ? 60 : 10);
      }
      return AppBar(
        backgroundColor: backgroundColor,
        titleSpacing: titleSpacing,
        centerTitle: true,
        title: effectiveTitle,
        actions: actions,
        foregroundColor: foregroundColor,
        automaticallyImplyLeading: includeBackButton,
        leading: leading ?? defaultLeading,
      );
    }

    // On macOS without a visible sidebar, the native traffic-light buttons sit
    // on the left edge, so defaultLeading moves to the right actions slot.
    final isNarrowMacOS = isMacOS && !showMasterPanel;
    final desktopLeading = leading ?? (isNarrowMacOS ? null : defaultLeading);
    final desktopActions = <Widget>[
      if (isNarrowMacOS && defaultLeading != null)
        Padding(
          padding: const EdgeInsets.only(
            left: A.mediumSpacing,
            right: A.smallSpacing,
          ),
          child: defaultLeading,
        ),
      ...?actions,
    ];

    final titlePadding = EdgeInsets.only(
      left: isNarrowMacOS && leading == null
          ? A.macOSTrafficLightsWidth
          : desktopLeading == null
          ? A.compactSpacing
          : A.tinySpacing,
      right: desktopActions.isEmpty ? A.compactSpacing : A.smallSpacing,
    );

    return Theme(
      data: context.theme.copyWith(
        appBarTheme: AppBarTheme.of(
          context,
        ).copyWith(scrolledUnderElevation: 0),
      ),
      child: YaruWindowTitleBar(
        heroTag: heroTag,
        titleSpacing: titleSpacing,
        actions: desktopActions,
        leading: desktopLeading,
        title: Padding(padding: titlePadding, child: effectiveTitle),
        border: BorderSide.none,
        backgroundColor:
            backgroundColor ?? context.theme.scaffoldBackgroundColor,
        style: style,
        foregroundColor: foregroundColor,
      ),
    );
  }

  @override
  Size get preferredSize => Size(
    0,
    isMobile
        ? (style == YaruTitleBarStyle.hidden ? 0 : kYaruTitleBarHeight)
        : kToolbarHeight,
  );
}

class SidebarButton extends StatelessWidget {
  const SidebarButton({super.key});

  @override
  Widget build(BuildContext context) {
    final iconSize = context.theme.iconTheme.size ?? 24.0;
    return Center(
      child: IconButton(
        onPressed: () {
          if (isMacOS) {
            masterScaffoldKey.currentState?.openEndDrawer();
          } else {
            masterScaffoldKey.currentState?.openDrawer();
          }
        },
        icon: Iconz.sidebar == Iconz.materialSidebar
            ? Transform.flip(flipX: true, child: Icon(Iconz.materialSidebar))
            : Icon(Iconz.sidebar, size: iconSize),
      ),
    );
  }
}
