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
    this.showSearchBarOnMobile,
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
  final bool? showSearchBarOnMobile;

  @override
  Widget build(BuildContext context) {
    final showMasterPanel = context.showMasterPanel;
    final showSidebarButton =
        !isMobile &&
        includeSidebarButton &&
        !showMasterPanel &&
        masterScaffoldKey.currentState?.isDrawerOpen == false;
    final canPop = ModalRoute.of(context)?.canPop == true;
    final showBackButton = includeBackButton && canPop;
    final effectiveShowSearchBar = isMobile
        ? showSearchBar && (showSearchBarOnMobile ?? !canPop)
        : showSearchBar;

    final embedMobileBackInSearchBar =
        isMobile &&
        showBackButton &&
        leading == null &&
        title == null &&
        effectiveShowSearchBar;
    final effectiveTitle =
        title ??
        (effectiveShowSearchBar
            ? MusicPodSearchBar(showBackButton: embedMobileBackInSearchBar)
            : const SizedBox.shrink());

    if (isMobile) {
      if (hideOnMobile) {
        return SizedBox(height: context.isPortrait ? 60 : 10);
      }
      final mobileLeading =
          leading ??
          (showBackButton && !embedMobileBackInSearchBar
              ? const NavBackButton()
              : null);
      final hasActions = actions != null && actions!.isNotEmpty;
      final mobileTitlePadding = EdgeInsets.only(
        left: mobileLeading == null ? A.defaultSpacing : A.tinySpacing,
        right: hasActions ? A.smallSpacing : A.defaultSpacing,
      );
      return AppBar(
        backgroundColor:
            backgroundColor ?? context.theme.scaffoldBackgroundColor,
        scrolledUnderElevation: 0,
        toolbarHeight: kToolbarHeight,
        titleSpacing: titleSpacing,
        centerTitle: true,
        automaticallyImplyLeading: false,
        leading: mobileLeading,
        title: Padding(padding: mobileTitlePadding, child: effectiveTitle),
        actions: actions,
        foregroundColor: foregroundColor,
      );
    }

    final Widget? defaultLeading = showSidebarButton
        ? const SidebarButton()
        : showBackButton
        ? const NavBackButton()
        : null;

    // On macOS without a visible sidebar, the native traffic-light buttons sit
    // on the left edge (76 px), wider than AppBar's 56 px leading slot, so
    // defaultLeading is placed inline right after the traffic-lights inset.
    final isNarrowMacOS = isMacOS && !showMasterPanel;
    final inlineMacOSLeading = isNarrowMacOS && leading == null;
    final desktopLeading = inlineMacOSLeading
        ? null
        : (leading ?? defaultLeading);
    final desktopActions = actions ?? const <Widget>[];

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

class SidebarButton extends StatelessWidget {
  const SidebarButton({super.key});

  @override
  Widget build(BuildContext context) {
    final iconSize = context.theme.iconTheme.size ?? 24.0;
    return Center(
      child: IconButton(
        onPressed: () => masterScaffoldKey.currentState?.openDrawer(),
        icon: Iconz.sidebar == Iconz.materialSidebar
            ? Transform.flip(flipX: true, child: Icon(Iconz.materialSidebar))
            : Icon(Iconz.sidebar, size: iconSize),
      ),
    );
  }
}
