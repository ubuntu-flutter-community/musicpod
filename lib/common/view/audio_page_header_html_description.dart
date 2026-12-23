import 'package:flutter/material.dart';

import '../../extensions/build_context_x.dart';
import '../theme/app_dimens.dart';
import 'adaptive_modal.dart';
import 'html_text.dart';
import 'ui_constants.dart';

class AudioPageHeaderHtmlDescription extends StatelessWidget {
  const AudioPageHeaderHtmlDescription({
    super.key,
    required this.description,
    required this.title,
    this.headerIcon,
  });

  final String description;
  final String title;
  final Widget? headerIcon;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: A.largeSpacing),
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: kAudioHeaderDescriptionWidth,
          maxHeight: 60,
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(A.buttonRadius),
          onTap: () => AdaptiveModal.show<void>(
            context: context,
            title: Text(title),
            headerIcon: headerIcon,
            showConfirm: false,
            scrollable: true,
            cancelLabel: context.l10n.back,
            content: HtmlText(
              text: description,
              color: context.colorScheme.onSurface,
              textAlign: TextAlign.justify,
            ),
          ),
          child: HtmlText(
            text: description,
            wrapInFakeScroll: true,
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
