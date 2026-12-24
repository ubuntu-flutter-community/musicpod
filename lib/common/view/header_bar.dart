import 'package:flutter/material.dart';
import 'package:yaru/yaru.dart';

import '../../extensions/build_context_x.dart';
import '../../extensions/platform_x.dart';
import '../../search/view/musicpod_search_bar.dart';
import '../theme/app_dimens.dart';
import 'global_keys.dart';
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
    if (isMobile) {
      if (hideOnMobile) {
        return SizedBox(height: context.isPortrait ? 60 : 10);
      }
      final config = _resolveMobileHeaderConfig(
        context,
        leading: leading,
        actions: actions,
        includeBackButton: includeBackButton,
        includeSidebarButton: includeSidebarButton,
        showSearchBar: showSearchBar,
      );
      return AppBar(
        backgroundColor:
            backgroundColor ?? context.theme.scaffoldBackgroundColor,
        scrolledUnderElevation: 0,
        toolbarHeight: kToolbarHeight,
        titleSpacing: titleSpacing,
        centerTitle: true,
        automaticallyImplyLeading: false,
        leading: config.leading,
        title: title != null
            ? Padding(padding: config.titlePadding, child: title)
            : null,
        actions: config.actions,
        foregroundColor: foregroundColor,
      );
    }

    final showMasterPanel = context.showMasterPanel;
    final showSidebarButton =
        includeSidebarButton &&
        !showMasterPanel &&
        masterScaffoldKey.currentState?.isDrawerOpen == false;
    final canPop = ModalRoute.of(context)?.canPop == true;
    final showBackButton = includeBackButton && canPop;

    final showSearchIcon = showSearchBar;

    final effectiveTitle = title ?? const SizedBox.shrink();

    final Widget? defaultLeading = showBackButton
        ? const NavBackButton()
        : showSidebarButton
        ? const SidebarButton()
        : null;

    // On macOS without a visible sidebar, the native traffic-light buttons sit
    // on the left edge (76 px), wider than AppBar's 56 px leading slot, so
    // defaultLeading is placed inline right after the traffic-lights inset.
    final isNarrowMacOS = isMacOS && !showMasterPanel;
    final inlineMacOSLeading = isNarrowMacOS && leading == null;
    final desktopLeading = inlineMacOSLeading
        ? null
        : (leading ?? defaultLeading);
    final desktopActions = [
      ...?actions,
      if (showSearchIcon)
        const Padding(
          padding: EdgeInsets.only(right: A.smallSpacing),
          child: MusicPodSearchBar.icon(),
        ),
    ];

    final desktopTitle = inlineMacOSLeading
        ? Padding(
            padding: EdgeInsets.only(
              left: A.macOSTrafficLightsWidth,
              right: desktopActions.isEmpty ? A.compactSpacing : A.smallSpacing,
            ),
            child: Row(
              children: [
                if (defaultLeading != null) ...[
                  defaultLeading,
                  const SizedBox(width: A.tinySpacing),
                ],
                Expanded(child: Center(child: effectiveTitle)),
              ],
            ),
          )
        : Padding(
            padding: EdgeInsets.only(
              left: desktopLeading == null ? A.compactSpacing : A.tinySpacing,
              right: desktopActions.isEmpty ? A.compactSpacing : A.smallSpacing,
            ),
            child: effectiveTitle,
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
        title: desktopTitle,
        border: BorderSide.none,
        backgroundColor:
            backgroundColor ?? context.theme.scaffoldBackgroundColor,
        style: style,
        foregroundColor: foregroundColor,
      ),
    );
  }

  @override
  Size get preferredSize =>
      Size(0, style == YaruTitleBarStyle.hidden ? 0 : kToolbarHeight);
}

class SliverHeaderBar extends StatelessWidget {
  const SliverHeaderBar({
    super.key,
    this.title,
    this.actions,
    this.titleSpacing = 0,
    this.backgroundColor,
    this.foregroundColor,
    this.includeBackButton = true,
    this.includeSidebarButton = true,
    this.leading,
    this.showSearchBar = true,
    this.floating = true,
    this.snap = true,
    this.pinned = false,
  });

  final Widget? title;
  final List<Widget>? actions;
  final double? titleSpacing;
  final Color? foregroundColor;
  final Color? backgroundColor;
  final bool includeBackButton;
  final bool includeSidebarButton;
  final Widget? leading;
  final bool showSearchBar;
  final bool floating;
  final bool snap;
  final bool pinned;

  @override
  Widget build(BuildContext context) {
    final config = _resolveMobileHeaderConfig(
      context,
      leading: leading,
      actions: actions,
      includeBackButton: includeBackButton,
      includeSidebarButton: includeSidebarButton,
      showSearchBar: showSearchBar,
    );

    return SliverAppBar(
      floating: floating,
      snap: snap,
      pinned: pinned,
      backgroundColor: backgroundColor ?? context.theme.scaffoldBackgroundColor,
      surfaceTintColor: Colors.transparent,
      scrolledUnderElevation: 0,
      toolbarHeight: kToolbarHeight,
      titleSpacing: titleSpacing,
      centerTitle: true,
      automaticallyImplyLeading: false,
      leading: config.leading,
      title: title != null
          ? Padding(padding: config.titlePadding, child: title)
          : null,
      actions: config.actions,
      foregroundColor: foregroundColor,
    );
  }
}

({Widget? leading, List<Widget> actions, EdgeInsets titlePadding})
_resolveMobileHeaderConfig(
  BuildContext context, {
  required Widget? leading,
  required List<Widget>? actions,
  required bool includeBackButton,
  required bool includeSidebarButton,
  required bool showSearchBar,
}) {
  final showMasterPanel = context.showMasterPanel;
  final showSidebarButton =
      includeSidebarButton &&
      !showMasterPanel &&
      masterScaffoldKey.currentState?.isDrawerOpen == false;
  final canPop = ModalRoute.of(context)?.canPop == true;
  final showBackButton = includeBackButton && canPop;

  final mobileLeading =
      leading ??
      (showBackButton
          ? const NavBackButton()
          : showSidebarButton
          ? const SidebarButton()
          : null);
  final mobileActions = [
    ...?actions,
    if (showSearchBar) const MusicPodSearchBar.icon(),
  ];
  final mobileTitlePadding = EdgeInsets.only(
    left: mobileLeading == null ? A.defaultSpacing : A.tinySpacing,
    right: mobileActions.isNotEmpty ? A.smallSpacing : A.defaultSpacing,
  );
  return (
    leading: mobileLeading,
    actions: mobileActions,
    titlePadding: mobileTitlePadding,
  );
}

class SidebarButton extends StatelessWidget {
  const SidebarButton({super.key});

  @override
  Widget build(BuildContext context) {
    final iconSize = context.theme.iconTheme.size ?? 24.0;
    return Center(
      child: IconButton(
        onPressed: () => masterScaffoldKey.currentState?.openDrawer(),
        icon: context.icons.sidebar == context.icons.materialSidebar
            ? Transform.flip(
                flipX: true,
                child: Icon(context.icons.materialSidebar),
              )
            : Icon(context.icons.sidebar, size: iconSize),
      ),
    );
  }
}
