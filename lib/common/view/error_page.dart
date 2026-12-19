import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:yaru/yaru.dart';

import '../../app/app_config.dart';
import '../../common/view/ui_constants.dart';
import '../../extensions/build_context_x.dart';
import '../../extensions/object_x.dart';
import '../../extensions/platform_x.dart';
import '../logging.dart';

class ErrorPage extends StatelessWidget {
  const ErrorPage({
    super.key,
    required this.error,
    this.onRetry,
    this.onRetryLabel,
    this.addQuitButton = false,
    this.stackTrace,
  });

  final Object? error;
  final StackTrace? stackTrace;
  final void Function()? onRetry;
  final String? onRetryLabel;
  final bool addQuitButton;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: isMobile
          ? AppBar(
              title: Text(context.l10n.oopsSomethingWentWrong),
              backgroundColor: Colors.transparent,
            )
          : YaruWindowTitleBar(
              title: Text(context.l10n.oopsSomethingWentWrong),
              border: BorderSide.none,
              backgroundColor: Colors.transparent,
            ),
      body: ErrorBody(
        error: error,
        stackTrace: stackTrace,
        onRetryLabel: onRetryLabel,
        onRetry: onRetry,
        addQuitButton: addQuitButton,
      ),
    );
  }
}

class ErrorBody extends StatelessWidget {
  const ErrorBody({
    super.key,
    required this.error,
    this.stackTrace,
    this.onRetry,
    this.onRetryLabel,
    this.addQuitButton = false,
    this.errorTextStyle,
  });

  final Object? error;
  final StackTrace? stackTrace;
  final void Function()? onRetry;
  final String? onRetryLabel;
  final bool addQuitButton;
  final TextStyle? errorTextStyle;

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => Logger.e(
        '${error.toString()} \n StackTrace: ${(stackTrace ?? StackTrace.current).toString()}',
        tag: '$ErrorPage',
        trace: stackTrace,
      ),
    );

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(kLargestSpace),
        child: SizedBox(
          width: 350,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SelectableText(
                error.localizedErrorMessage(context.l10n),
                style:
                    errorTextStyle ??
                    context.textTheme.headlineSmall?.copyWith(
                      color: context.colorScheme.onSurface,
                    ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 2 * kLargestSpace),
              Column(
                mainAxisSize: MainAxisSize.min,
                spacing: kMediumSpace,
                children: [
                  if (onRetry != null)
                    ...[
                      ElevatedButton.icon(
                        icon: const Icon(YaruIcons.refresh),
                        onPressed: onRetry,
                        label: Text(onRetryLabel ?? context.l10n.tryReconnect),
                      ),
                      ErrorReportButton(
                        error: error ?? 'Unknown error',
                        stackTrace: stackTrace,
                      ),
                      if (addQuitButton)
                        OutlinedButton.icon(
                          icon: const Icon(YaruIcons.window_close),
                          onPressed: () => exit(0),
                          label: Text(context.l10n.closeApp),
                        ),
                    ].map((e) => SizedBox(width: 250.0, child: e)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ErrorReportButton extends StatelessWidget {
  const ErrorReportButton({super.key, required this.error, this.stackTrace});

  final Object error;
  final StackTrace? stackTrace;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: AppConfig.repoReportIssueUrl,
      child: OutlinedButton.icon(
        icon: const Icon(YaruIcons.send),
        onPressed: () {
          final String body =
              '''
**Describe the bug**

A clear and concise description of what the bug is.

**To Reproduce**
Steps to reproduce the behavior:
1. Go to '...'
2. Click on '....'
3. Scroll down to '....'
4. See error

**Screenshots**
If applicable, add screenshots to help explain your problem.

**Additional context**
Add any other context about the problem here.

**Error Log**
```
------------ Platform: ------------
Platform: ${kIsWeb ? 'Web' : Platform.operatingSystem} ${kIsWeb ? '' : Platform.operatingSystemVersion}

------------ Error: ------------
${error.toString().splitMapJoin(RegExp('.{1,100}'), onMatch: (m) => '${m.group(0)}\n', onNonMatch: (n) => n)}
${(stackTrace ?? StackTrace.current).toString()}
```
                      ''';
          launchUrl(
            Uri(
              scheme: AppConfig.scheme,
              host: AppConfig.host,
              path: AppConfig.repoReportIssueUrl,
              queryParameters: {
                'title':
                    'fix: ${error.toString().split(':').firstOrNull ?? 'error'}',
                'body': body,
              },
            ),
          );
        },
        label: Text(context.l10n.reportIssue),
      ),
    );
  }
}
