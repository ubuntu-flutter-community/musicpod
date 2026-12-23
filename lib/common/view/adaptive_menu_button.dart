import 'package:flutter/material.dart';

import '../../extensions/build_context_x.dart';
import '../theme/app_dimens.dart';
import 'adaptive_modal.dart';

@immutable
class AdaptiveMenuAction {
  const AdaptiveMenuAction({
    required this.icon,
    required this.label,
    required this.onTap,
    this.selected = false,
  });

  final IconData icon;
  final String label;
  final void Function() onTap;
  final bool selected;
}

class AdaptiveMenuButton extends StatefulWidget {
  const AdaptiveMenuButton({
    super.key,
    required this.actionsBuilder,
    this.title,
    this.subtitle,
    this.headerLeading,
    this.headerTrailing,
    this.footer,
    this.icon,
    this.tooltip,
    this.enabled = true,
  });

  final List<AdaptiveMenuAction> Function(BuildContext context) actionsBuilder;
  final Widget? title;
  final Widget? subtitle;
  final Widget? headerLeading;
  final Widget? headerTrailing;
  final Widget? footer;
  final Widget? icon;
  final String? tooltip;
  final bool enabled;

  @override
  State<AdaptiveMenuButton> createState() => _AdaptiveMenuButtonState();
}

class _AdaptiveMenuButtonState extends State<AdaptiveMenuButton> {
  List<AdaptiveMenuAction> _cachedActions = const [];

  @override
  Widget build(BuildContext context) {
    final effectiveIcon = widget.icon ?? Icon(context.icons.viewMore);
    final effectiveTooltip = widget.tooltip ?? context.l10n.moreOptions;

    if (context.isPortrait) {
      return IconButton(
        tooltip: effectiveTooltip,
        onPressed: widget.enabled ? () => _openBottomSheet(context) : null,
        icon: effectiveIcon,
      );
    }

    final colorScheme = context.colorScheme;
    return MenuAnchor(
      onOpen: () => setState(() {
        _cachedActions = widget.actionsBuilder(context);
      }),
      menuChildren: [
        for (final action in _cachedActions)
          MenuItemButton(
            onPressed: action.onTap,
            leadingIcon: Icon(
              action.icon,
              color: action.selected ? colorScheme.primary : null,
            ),
            child: Text(
              action.label,
              style: action.selected
                  ? TextStyle(color: colorScheme.primary)
                  : null,
            ),
          ),
        if (widget.footer != null)
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: A.compactSpacing,
              vertical: A.smallSpacing,
            ),
            child: widget.footer!,
          ),
      ],
      builder: (context, controller, _) => IconButton(
        tooltip: effectiveTooltip,
        onPressed: widget.enabled
            ? () {
                if (controller.isOpen) {
                  controller.close();
                } else {
                  setState(() {
                    _cachedActions = widget.actionsBuilder(context);
                  });
                  controller.open();
                }
              }
            : null,
        icon: effectiveIcon,
      ),
    );
  }

  Future<void> _openBottomSheet(BuildContext context) {
    final actions = widget.actionsBuilder(context);

    return AdaptiveModal.show<void>(
      context: context,
      builder: (modalContext, asBottomSheet) {
        final colorScheme = modalContext.colorScheme;
        return AdaptiveModal<void>(
          presentAsBottomSheet: asBottomSheet,
          title: widget.title,
          subtitle: widget.subtitle,
          headerIcon: widget.headerLeading,
          cancelLabel: context.l10n.back,
          additionalActions: [
            if (widget.headerTrailing != null) widget.headerTrailing!,
          ],
          showConfirm: false,
          showCancel: true,
          scrollable: true,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: A.mediumSpacing,
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: A.smallSpacing,
            children: [
              for (final action in actions)
                ListTile(
                  selected: action.selected,
                  selectedColor: colorScheme.primary,
                  leading: Icon(action.icon),
                  title: Text(action.label),
                  onTap: () {
                    Navigator.of(modalContext).pop();
                    action.onTap();
                  },
                ),
              if (widget.footer != null) ...[
                const SizedBox(height: A.smallSpacing),
                widget.footer!,
              ],
            ],
          ),
        );
      },
    );
  }
}
