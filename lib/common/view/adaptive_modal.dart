import 'package:flutter/material.dart';

import '../../extensions/build_context_x.dart';
import '../../extensions/color_scheme_x.dart';
import '../../extensions/color_x.dart';
import '../theme/app_dimens.dart';
import '../util/result.dart';
import 'modal_avatar.dart';

export 'modal_avatar.dart';

class AdaptiveModal<T> extends StatefulWidget {
  const AdaptiveModal({
    super.key,
    this.onConfirm,
    this.initialFuture,
    this.onCancel,
    this.additionalActions,
    this.title,
    this.subtitle,
    this.avatarContent,
    this.headerIcon,
    this.headerIconData,
    this.loadingTitle,
    this.content,
    this.showCancel = true,
    this.showConfirm = true,
    this.confirmLabel,
    this.cancelLabel,
    this.confirmEnabled = true,
    this.createErrorText,
    this.onError,
    this.onErrorConfirm,
    this.loadingIndicator,
    this.dialogWidth = DialogWidth.medium,
    this.titlePadding,
    this.contentPadding,
    this.headerPadding,
    this.subtitlePadding,
    this.actionsPadding,
    this.modalLevel = ModalLevel.info,
    this.presentAsBottomSheet = false,
    this.avatarModalLevel,
    this.destructiveActionStyle = ModalButtonStyle.outlined,
    this.cancelButtonStyle = ModalButtonStyle.outlined,
    this.barrierDismissible = true,
    this.popOnDone = true,
    this.fillVerticalSpace = false,
  });

  final dynamic Function()? onConfirm;
  final Future<T> Function()? initialFuture;
  final dynamic Function()? onCancel;
  final List<Widget>? additionalActions;
  final Widget? title;
  final Widget? subtitle;
  final Widget? avatarContent;
  final Widget? headerIcon;
  final IconData? headerIconData;
  final Widget? loadingTitle;
  final Widget? content;
  final bool showCancel;
  final bool showConfirm;
  final String? confirmLabel;
  final String? cancelLabel;
  final bool confirmEnabled;
  final String? Function(Object? error)? createErrorText;
  final String Function(Object? error)? onError;
  final void Function()? onErrorConfirm;
  final Widget? loadingIndicator;
  final ModalLevel modalLevel;
  final ModalLevel? avatarModalLevel;
  final ModalButtonStyle destructiveActionStyle;
  final ModalButtonStyle cancelButtonStyle;
  final DialogWidth dialogWidth;
  final EdgeInsetsGeometry? titlePadding;
  final EdgeInsetsGeometry? contentPadding;
  final EdgeInsetsGeometry? headerPadding;
  final EdgeInsetsGeometry? subtitlePadding;
  final EdgeInsetsGeometry? actionsPadding;

  final bool presentAsBottomSheet;
  final bool barrierDismissible;
  final bool popOnDone;
  final bool fillVerticalSpace;

  /// Shows the confirmation as a modal.
  ///
  /// The modal is presented as a bottom sheet when [BuildContextX.isPortrait]
  /// is `true` (e.g. phones held upright) and as a centered dialog otherwise
  /// (tablets / landscape / desktop / web).
  ///
  /// Returns a [Result]: the value of [initialFuture] / [onConfirm] on success,
  /// or a [Failure] when the modal is cancelled or dismissed.
  static Future<Result<T, Exception>> show<T>({
    required BuildContext context,
    Key? key,
    dynamic Function()? onConfirm,
    Future<T> Function()? initialFuture,
    Widget? title,
    Widget? subtitle,
    Widget? avatarContent,
    Widget? headerIcon,
    IconData? headerIconData,
    Widget? loadingTitle,
    Widget? content,
    String? confirmLabel,
    String? cancelLabel,
    bool barrierDismissible = true,
    bool confirmEnabled = true,
    List<Widget>? additionalActions,
    dynamic Function()? onCancel,
    bool showCancel = true,
    bool showConfirm = true,
    String? Function(Object? error)? createErrorText,
    String Function(Object? error)? onError,
    void Function()? onErrorConfirm,
    Widget? loadingIndicator,
    ModalLevel modalLevel = ModalLevel.info,
    ModalLevel? modalAvatarLevel,
    ModalButtonStyle destructiveActionStyle = ModalButtonStyle.outlined,
    ModalButtonStyle cancelButtonStyle = ModalButtonStyle.outlined,
    DialogWidth dialogWidth = DialogWidth.medium,
    EdgeInsetsGeometry? titlePadding,
    EdgeInsetsGeometry? contentPadding,
    EdgeInsetsGeometry? headerPadding,
    EdgeInsetsGeometry? subtitlePadding,
    EdgeInsetsGeometry? actionsPadding,
    Widget Function(BuildContext context, bool asBottomSheet)? builder,
    bool popOnDone = true,
    bool fillVerticalSpace = false,
  }) async {
    final asBottomSheet = context.isPortrait;

    Widget builderFn(BuildContext context, {required bool asBottomSheet}) =>
        AdaptiveModal<T>(
          key: key,
          title: title,
          subtitle: subtitle,
          avatarContent: avatarContent,
          headerIcon: headerIcon,
          headerIconData: headerIconData,
          content: content,
          onConfirm: onConfirm,
          initialFuture: initialFuture,
          confirmLabel: confirmLabel,
          cancelLabel: cancelLabel,
          confirmEnabled: confirmEnabled,
          additionalActions: additionalActions,
          onCancel: onCancel,
          showCancel: showCancel,
          showConfirm: showConfirm,
          loadingTitle: loadingTitle,
          createErrorText: createErrorText,
          onError: onError,
          onErrorConfirm: onErrorConfirm,
          loadingIndicator: loadingIndicator,
          modalLevel: modalLevel,
          avatarModalLevel: modalAvatarLevel,
          destructiveActionStyle: destructiveActionStyle,
          cancelButtonStyle: cancelButtonStyle,
          presentAsBottomSheet: asBottomSheet,
          barrierDismissible: barrierDismissible,
          dialogWidth: dialogWidth,
          titlePadding: titlePadding,
          contentPadding: contentPadding,
          headerPadding: headerPadding,
          subtitlePadding: subtitlePadding,
          actionsPadding: actionsPadding,
          popOnDone: popOnDone,
          fillVerticalSpace: fillVerticalSpace,
        );

    // The route is typed `Result<dynamic, Exception>` on purpose: when an
    // AdaptiveModal is embedded via [builder] it is built as
    // AdaptiveModal<dynamic> and pops a Result<dynamic, Exception>. A
    // Result<T, Exception> route would reject that value (generics are
    // invariant), aborting the pop. Every Result<S, Exception> is a subtype of
    // Result<dynamic, Exception>, so any embedding pops successfully.
    final Result<dynamic, Exception>? result;
    if (asBottomSheet) {
      result = await showModalBottomSheet<Result<dynamic, Exception>>(
        context: context,
        useRootNavigator: true,
        isScrollControlled: true,
        useSafeArea: true,
        isDismissible: barrierDismissible,
        enableDrag: barrierDismissible,
        showDragHandle: barrierDismissible,
        builder: (context) =>
            builder?.call(context, asBottomSheet) ??
            builderFn(context, asBottomSheet: asBottomSheet),
      );
    } else {
      result = await showDialog<Result<dynamic, Exception>>(
        context: context,
        barrierDismissible: barrierDismissible,
        builder: (context) =>
            builder?.call(context, asBottomSheet) ??
            builderFn(context, asBottomSheet: asBottomSheet),
      );
    }

    return switch (result) {
      Success(:final value) => Success(value as T),
      Failure(:final error) => Failure(error),
      null => Failure(Exception('AdaptiveModal canceled')),
    };
  }

  @override
  State<AdaptiveModal<T>> createState() => _AdaptiveModalState();
}

class _AdaptiveModalState<T> extends State<AdaptiveModal<T>> {
  bool _loading = false;
  String? _error;
  Object? _errorObject;

  void _popResult(Result<T, Exception> result) {
    if (mounted && Navigator.of(context).canPop() && widget.popOnDone) {
      Navigator.of(context).pop<Result<T, Exception>>(result);
    }
  }

  String _resolveErrorText(Object error) =>
      widget.createErrorText?.call(error) ??
      widget.onError?.call(error) ??
      error.toString();

  @override
  void initState() {
    super.initState();
    if (widget.initialFuture != null) {
      _loading = true;
      widget.initialFuture!()
          .then((value) => _popResult(Success(value)))
          .catchError((Object error, StackTrace stackTrace) {
            setState(() {
              _loading = false;
              _errorObject = error;
              _error = _resolveErrorText(error);
            });
          });
    }
  }

  void _onConfirmErrorPressed() {
    widget.onErrorConfirm?.call();
    final error = _errorObject;
    _popResult(
      Failure(
        error is Exception
            ? error
            : Exception(error?.toString() ?? 'AdaptiveModal error'),
      ),
    );
  }

  void _onCancelPressed() {
    if (widget.onCancel != null) {
      if (widget.onCancel is Future<T> Function()) {
        setState(() => _loading = true);
        widget.onCancel!()
            .then((_) {
              _popResult(Failure(Exception('AdaptiveModal canceled')));
            })
            .catchError((error) {
              setState(() {
                _loading = false;
                _error = error.toString();
              });
            });
      } else {
        _popResult(Failure(Exception('AdaptiveModal canceled')));
        widget.onCancel?.call();
      }
    } else {
      _popResult(Failure(Exception('AdaptiveModal canceled')));
    }
  }

  void _onConfirmPressed() {
    if (widget.onConfirm != null) {
      if (widget.onConfirm is Future<T> Function()) {
        setState(() => _loading = true);
        widget.onConfirm!()
            .then((value) {
              _popResult(Success(value as T));
            })
            .catchError((Object error, StackTrace stackTrace) {
              setState(() {
                _loading = false;
                _errorObject = error;
                _error = _resolveErrorText(error);
              });
            });
      } else {
        _popResult(Success(null as T));
        widget.onConfirm!();
      }
    } else {
      _popResult(Success(null as T));
    }
  }

  VoidCallback? get _confirmCallback =>
      _loading ? null : (widget.confirmEnabled ? _onConfirmPressed : null);

  VoidCallback? get _cancelCallback => _loading ? null : _onCancelPressed;

  Widget _buildConfirmButton(BuildContext context, {bool fullWidth = false}) {
    final l10n = context.l10n;
    final label = widget.confirmLabel ?? l10n.ok;
    final isError = widget.modalLevel == ModalLevel.error;
    final isDestructiveOutlined =
        isError && widget.destructiveActionStyle == ModalButtonStyle.outlined;

    final Widget button;
    if (isDestructiveOutlined) {
      button = OutlinedButton(
        onPressed: _confirmCallback,
        style: OutlinedButton.styleFrom(
          foregroundColor: context.colorScheme.error,
          side: BorderSide(color: context.colorScheme.error),
        ),
        child: Text(label),
      );
    } else {
      button = ElevatedButton(
        onPressed: _confirmCallback,
        style: isError
            ? ElevatedButton.styleFrom(
                backgroundColor: context.colorScheme.error,
                foregroundColor: context.colorScheme.onError,
              )
            : null,
        child: Text(label),
      );
    }
    return fullWidth ? SizedBox(width: double.infinity, child: button) : button;
  }

  Widget _buildCancelButton(BuildContext context, {bool fullWidth = false}) {
    final l10n = context.l10n;
    final label = widget.cancelLabel ?? l10n.cancel;
    final Widget button;
    if (widget.cancelButtonStyle == ModalButtonStyle.elevated) {
      button = ElevatedButton(onPressed: _cancelCallback, child: Text(label));
    } else {
      button = OutlinedButton(onPressed: _cancelCallback, child: Text(label));
    }
    return fullWidth ? SizedBox(width: double.infinity, child: button) : button;
  }

  Widget _buildErrorButton(BuildContext context, {bool fullWidth = false}) {
    final l10n = context.l10n;
    final button = OutlinedButton(
      onPressed: _onConfirmErrorPressed,
      child: Text(l10n.ok),
    );
    return fullWidth ? SizedBox(width: double.infinity, child: button) : button;
  }

  List<Widget> _buildBottomSheetActions(BuildContext context) {
    if (_error != null) {
      return [_buildErrorButton(context, fullWidth: true)];
    }
    if (widget.initialFuture != null) return const [];
    return [
      if (widget.showConfirm) _buildConfirmButton(context, fullWidth: true),
      if (widget.additionalActions != null)
        ...widget.additionalActions!.map(
          (e) => SizedBox(width: double.infinity, child: e),
        ),
      if (widget.showCancel) _buildCancelButton(context, fullWidth: true),
    ];
  }

  List<Widget> _buildDialogActions(BuildContext context) {
    if (_error != null) {
      return [_buildErrorButton(context)];
    }
    if (widget.initialFuture != null) return const [];
    return [
      if (widget.showCancel) _buildCancelButton(context),
      ...?widget.additionalActions,
      if (widget.showConfirm) _buildConfirmButton(context),
    ];
  }

  Widget _buildHeader(
    BuildContext context, {
    required Widget? title,
    required bool isBottomSheet,
  }) {
    final colorScheme = context.colorScheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.initialFuture == null)
          Padding(
            padding:
                widget.headerPadding ??
                (isBottomSheet
                    ? const EdgeInsets.only(top: A.smallSpacing)
                    : const EdgeInsets.only(
                        left: A.bigSpacing,
                        right: A.bigSpacing,
                        top: 40,
                      )),
            child:
                widget.headerIcon ??
                ModalAvatar(
                  iconData: widget.headerIconData,
                  type: widget.avatarModalLevel ?? widget.modalLevel,
                  icon: widget.avatarContent,
                ),
          )
        else
          const SizedBox(height: 40),
        if (title != null)
          Padding(
            padding:
                widget.titlePadding ??
                (isBottomSheet
                    ? const EdgeInsets.only(top: A.smallSpacing)
                    : const EdgeInsets.only(
                        top: A.defaultSpacing,
                        bottom: A.compactSpacing,
                      )),
            child: DefaultTextStyle(
              style: _dialogTitleTextStyle(colorScheme),
              textAlign: TextAlign.center,
              child: title,
            ),
          )
        else
          SizedBox(height: isBottomSheet ? A.smallSpacing : A.defaultSpacing),
        if (widget.subtitle != null)
          Padding(
            padding:
                widget.subtitlePadding ??
                (isBottomSheet
                    ? const EdgeInsets.only(
                        bottom: A.defaultSpacing,
                        top: A.smallSpacing,
                      )
                    : const EdgeInsets.only(
                        top: A.smallSpacing,
                        left: A.defaultSpacing,
                        right: A.defaultSpacing,
                      )),
            child: DefaultTextStyle(
              style: _dialogSubtitleTextStyle(colorScheme),
              textAlign: TextAlign.center,
              child: widget.subtitle!,
            ),
          )
        else if (isBottomSheet)
          const SizedBox(height: A.defaultSpacing),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final content = _error != null
        ? Padding(
            padding: const EdgeInsets.all(A.smallSpacing),
            child: Text(
              _error!,
              style: context.textTheme.bodyLarge!.copyWith(
                color: context.colorScheme.error,
              ),
              textAlign: TextAlign.center,
            ),
          )
        : _loading
        ? (widget.loadingIndicator ??
              const SizedBox.square(
                dimension: 60,
                child: Center(
                  child: SizedBox.square(
                    dimension: 24,
                    child: CircularProgressIndicator(),
                  ),
                ),
              ))
        : widget.content != null
        ? DefaultTextStyle(
            style:
                context.textTheme.bodyMedium?.copyWith(height: 1.6) ??
                const TextStyle(height: 1.6),
            child: widget.content!,
          )
        : null;

    final title = _loading ? widget.loadingTitle : widget.title;

    final Widget modalWidget;
    if (widget.presentAsBottomSheet) {
      final sheetActions = _buildBottomSheetActions(context);
      final sheetBody = SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: Column(
            mainAxisSize: widget.fillVerticalSpace
                ? MainAxisSize.max
                : MainAxisSize.min,
            children: [
              Flexible(
                fit: widget.fillVerticalSpace ? FlexFit.tight : FlexFit.loose,
                child: SingleChildScrollView(
                  padding:
                      widget.contentPadding ??
                      const EdgeInsets.symmetric(horizontal: A.bigSpacing),
                  physics: const ClampingScrollPhysics(),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _buildHeader(context, title: title, isBottomSheet: true),
                      if (content != null)
                        DefaultTextStyle(
                          style: _dialogSubtitleTextStyle(context.colorScheme),
                          textAlign: TextAlign.center,
                          child: content,
                        ),
                    ],
                  ),
                ),
              ),
              if (sheetActions.isNotEmpty)
                Padding(
                  padding:
                      widget.actionsPadding ??
                      const EdgeInsets.fromLTRB(
                        A.bigSpacing,
                        A.defaultSpacing,
                        A.bigSpacing,
                        A.bigSpacing,
                      ),
                  child: Column(
                    spacing: A.smallSpacing,
                    children: sheetActions,
                  ),
                )
              else
                const SizedBox(height: A.bigSpacing),
            ],
          ),
        ),
      );

      modalWidget = widget.fillVerticalSpace
          ? FractionallySizedBox(heightFactor: 1.0, child: sheetBody)
          : sheetBody;
    } else {
      modalWidget = AlertDialog(
        constraints: BoxConstraints(
          maxWidth: widget.dialogWidth.width,
          minWidth: widget.dialogWidth.width,
        ),
        titlePadding: EdgeInsets.zero,
        title: Stack(
          alignment: Alignment.topCenter,
          children: [
            _buildHeader(context, title: title, isBottomSheet: false),
            if (widget.barrierDismissible)
              Positioned(
                top: A.smallSpacing,
                right: A.smallSpacing,
                child: IconButton(
                  padding: EdgeInsets.zero,
                  style: IconButton.styleFrom(
                    minimumSize: const Size.square(A.tinyButtonSize),
                    maximumSize: const Size.square(A.tinyButtonSize),
                  ),
                  icon: Icon(
                    context.icons.close,
                    color: context.colorScheme.onSurfaceVariant,
                    size: A.tinyButtonIconSize,
                  ),
                  onPressed: _cancelCallback,
                ),
              ),
          ],
        ),
        scrollable: false,
        content: content != null
            ? SingleChildScrollView(
                physics: const ClampingScrollPhysics(),
                child: content,
              )
            : null,
        contentPadding:
            widget.contentPadding ??
            const EdgeInsets.only(
              left: A.bigSpacing,
              right: A.bigSpacing,
              top: A.compactSpacing,
            ),
        actionsAlignment: MainAxisAlignment.end,
        actionsOverflowAlignment: OverflowBarAlignment.center,
        actionsPadding:
            widget.actionsPadding ?? const EdgeInsets.all(A.defaultSpacing),
        actionsOverflowButtonSpacing: A.mediumSpacing,
        actions: _buildDialogActions(context),
      );
    }

    return PopScope(
      canPop: widget.barrierDismissible && !_loading,
      child: modalWidget,
    );
  }
}

enum ModalLevel {
  warning,
  error,
  info,
  success,
  neutral;

  Color getColor(ColorScheme colorScheme) => (switch (this) {
    ModalLevel.warning => colorScheme.warning,
    ModalLevel.error => colorScheme.error,
    ModalLevel.info => colorScheme.primary,
    ModalLevel.success => colorScheme.success,
    ModalLevel.neutral => colorScheme.surface,
  }).contrastColor;
}

enum DialogWidth {
  small,
  medium,
  large;

  double get width => switch (this) {
    DialogWidth.small => A.dialogWidthSmall,
    DialogWidth.medium => A.dialogWidthMedium,
    DialogWidth.large => A.dialogWidthLarge,
  };
}

enum ModalButtonStyle { elevated, outlined }

TextStyle _dialogTitleTextStyle(ColorScheme colorScheme) => TextStyle(
  color: colorScheme.onSurface,
  fontSize: 18,
  fontWeight: FontWeight.w600,
);

TextStyle _dialogSubtitleTextStyle(ColorScheme colorScheme) => TextStyle(
  color: colorScheme.onSurfaceVariant,
  fontSize: 14,
  fontWeight: FontWeight.normal,
  height: 1.5,
);
