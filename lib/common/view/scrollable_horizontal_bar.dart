import 'package:flutter/material.dart';

import '../../extensions/build_context_x.dart';
import '../theme/app_dimens.dart';

/// Horizontally scrollable container that automatically shows left/right
/// chevron buttons with a smooth transition whenever its content overflows
/// the available width.
///
/// Pass either [child] for arbitrary horizontal content, or [children] with
/// [selectedIndex] to automatically center the selected item whenever
/// [selectedIndex] changes. When [onSelectedIndexChanged] is also provided,
/// the left/right chevron buttons step directly to the previous/next item.
class ScrollableHorizontalBar extends StatefulWidget {
  const ScrollableHorizontalBar({
    super.key,
    this.child,
    this.children,
    this.scrollViewBuilder,
    this.selectedIndex,
    this.onSelectedIndexChanged,
    this.spacing = 0,
    this.padding,
    this.scrollStep = 220,
    this.shrinkWrap = false,
    this.chevronSize = A.titleBarSearchHeight,
    this.showButtons = false,
  }) : assert(
         (child != null ? 1 : 0) +
                 (children != null ? 1 : 0) +
                 (scrollViewBuilder != null ? 1 : 0) ==
             1,
         'Provide exactly one of child, children, or scrollViewBuilder.',
       );

  final Widget? child;
  final List<Widget>? children;
  final Widget Function(BuildContext context, ScrollController controller)?
  scrollViewBuilder;
  final int? selectedIndex;
  final void Function(int)? onSelectedIndexChanged;
  final double spacing;
  final EdgeInsetsGeometry? padding;
  final double scrollStep;
  final bool shrinkWrap;
  final double chevronSize;
  final bool showButtons;

  @override
  State<ScrollableHorizontalBar> createState() =>
      _ScrollableHorizontalBarState();
}

class _ScrollableHorizontalBarState extends State<ScrollableHorizontalBar> {
  final ScrollController _controller = ScrollController();
  List<GlobalKey> _itemKeys = const [];
  bool _canScrollLeft = false;
  bool _canScrollRight = false;

  @override
  void initState() {
    super.initState();
    _syncItemKeys();
    _controller.addListener(_updateScrollArrows);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _updateScrollArrows();
      if (widget.selectedIndex != null && widget.selectedIndex! > 0) {
        _centerSelectedItem();
      }
    });
  }

  @override
  void didUpdateWidget(covariant ScrollableHorizontalBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if ((widget.children?.length ?? 0) != _itemKeys.length) {
      _syncItemKeys();
    }
    if (widget.selectedIndex != oldWidget.selectedIndex &&
        widget.selectedIndex != null) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _centerSelectedItem(),
      );
    }
  }

  void _syncItemKeys() {
    final count = widget.children?.length ?? 0;
    _itemKeys = List.generate(count, (_) => GlobalKey());
  }

  Future<void> _centerSelectedItem() async {
    if (!mounted) return;
    final idx = widget.selectedIndex;
    if (idx == null || idx < 0 || idx >= _itemKeys.length) return;
    final itemContext = _itemKeys[idx].currentContext;
    if (itemContext == null) return;
    await Scrollable.ensureVisible(
      itemContext,
      alignment: 0.5,
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
    );
    _updateScrollArrows();
  }

  @override
  void dispose() {
    _controller.removeListener(_updateScrollArrows);
    _controller.dispose();
    super.dispose();
  }

  void _updateScrollArrows() {
    if (!mounted || !_controller.hasClients) return;
    final position = _controller.position;
    if (!position.hasContentDimensions) return;

    final hasOverflow = position.maxScrollExtent > 1.0;
    final canLeft = hasOverflow && position.pixels > 1.0;
    final canRight =
        hasOverflow && position.pixels < position.maxScrollExtent - 1.0;
    if (canLeft != _canScrollLeft || canRight != _canScrollRight) {
      setState(() {
        _canScrollLeft = canLeft;
        _canScrollRight = canRight;
      });
    }
  }

  Future<void> _scrollBy(double delta) async {
    if (!_controller.hasClients) return;
    final position = _controller.position;
    final target = (position.pixels + delta).clamp(
      position.minScrollExtent,
      position.maxScrollExtent,
    );
    await _controller.animateTo(
      target,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOutCubic,
    );
    _updateScrollArrows();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scrollView = NotificationListener<ScrollMetricsNotification>(
      onNotification: (_) {
        WidgetsBinding.instance.addPostFrameCallback(
          (_) => _updateScrollArrows(),
        );
        return false;
      },
      child:
          widget.scrollViewBuilder?.call(context, _controller) ??
          SingleChildScrollView(
            controller: _controller,
            scrollDirection: Axis.horizontal,
            padding: widget.padding,
            child:
                widget.child ??
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (var i = 0; i < widget.children!.length; i++)
                      Padding(
                        padding: EdgeInsets.only(
                          left: i == 0 ? 0 : widget.spacing,
                        ),
                        child: KeyedSubtree(
                          key: _itemKeys[i],
                          child: widget.children![i],
                        ),
                      ),
                  ],
                ),
          ),
    );

    final Widget content = (_canScrollLeft || _canScrollRight)
        ? ShaderMask(
            blendMode: BlendMode.dstIn,
            shaderCallback: (bounds) => LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [
                if (_canScrollLeft) Colors.transparent else Colors.black,
                if (_canScrollLeft) Colors.transparent else Colors.black,
                Colors.black,
                Colors.black,
                if (_canScrollRight) Colors.transparent else Colors.black,
                if (_canScrollRight) Colors.transparent else Colors.black,
              ],
              stops: const [0.0, 0.015, 0.07, 0.93, 0.985, 1.0],
            ).createShader(Rect.fromLTWH(0, 0, bounds.width, bounds.height)),
            // Keep scrollView 1px inside ShaderMask's maskRect so fractional
            // HiDPI widths never leave an unmasked 1px sliver on the right edge.
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 1),
              child: scrollView,
            ),
          )
        : scrollView;

    if (!widget.showButtons) {
      return content;
    }

    final stepMode =
        widget.onSelectedIndexChanged != null &&
        widget.selectedIndex != null &&
        widget.children != null &&
        widget.children!.isNotEmpty;
    final showLeft = stepMode ? widget.selectedIndex! > 0 : _canScrollLeft;
    final showRight = stepMode
        ? widget.selectedIndex! < widget.children!.length - 1
        : _canScrollRight;

    return Row(
      mainAxisSize: widget.shrinkWrap ? MainAxisSize.min : MainAxisSize.max,
      children: [
        _ScrollChevronButton(
          visible: showLeft,
          icon: context.icons.goBack,
          tooltip: l10n.back,
          size: widget.chevronSize,
          onPressed: stepMode
              ? () => widget.onSelectedIndexChanged!(widget.selectedIndex! - 1)
              : () => _scrollBy(-widget.scrollStep),
        ),
        Flexible(
          fit: widget.shrinkWrap ? FlexFit.loose : FlexFit.tight,
          child: content,
        ),
        _ScrollChevronButton(
          visible: showRight,
          icon: context.icons.goNext,
          tooltip: l10n.next,
          size: widget.chevronSize,
          onPressed: stepMode
              ? () => widget.onSelectedIndexChanged!(widget.selectedIndex! + 1)
              : () => _scrollBy(widget.scrollStep),
        ),
      ],
    );
  }
}

class _ScrollChevronButton extends StatelessWidget {
  const _ScrollChevronButton({
    required this.visible,
    required this.icon,
    required this.tooltip,
    required this.size,
    required this.onPressed,
  });

  final bool visible;
  final IconData icon;
  final String tooltip;
  final double size;
  final void Function() onPressed;

  @override
  Widget build(BuildContext context) {
    return Center(
      widthFactor: 1,
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 180),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        transitionBuilder: (child, animation) => FadeTransition(
          opacity: animation,
          child: SizeTransition(
            axis: Axis.horizontal,
            sizeFactor: animation,
            child: Center(widthFactor: 1, child: child),
          ),
        ),
        child: visible
            ? Padding(
                key: ValueKey(icon),
                padding: const EdgeInsets.symmetric(horizontal: A.smallSpacing),
                child: IconButton(
                  style:
                      IconButton.styleFrom(
                        foregroundColor: context.colorScheme.onSurface,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        minimumSize: Size.square(size),
                        fixedSize: Size.square(size),
                        padding: EdgeInsets.zero,
                        shape: const CircleBorder(),
                      ).copyWith(
                        backgroundColor: WidgetStateProperty.resolveWith(
                          (states) => context.colorScheme.onSurface.withValues(
                            alpha: states.contains(WidgetState.hovered)
                                ? 0.2
                                : 0.1,
                          ),
                        ),
                      ),
                  iconSize: A.iconSize,
                  icon: Icon(icon),
                  tooltip: tooltip,
                  onPressed: onPressed,
                ),
              )
            : const SizedBox.shrink(key: ValueKey('hidden')),
      ),
    );
  }
}
