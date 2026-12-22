import 'package:cached_network_image_ce/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../extensions/build_context_x.dart';
import '../logging.dart';
import '../theme/app_dimens.dart';
import '../util/failed_image_urls.dart';
import '../util/image_cache_manager.dart';
import 'icons.dart';
import 'progress.dart';

class SafeNetworkImage extends StatelessWidget {
  const SafeNetworkImage({
    super.key,
    required this.url,
    this.filterQuality = FilterQuality.medium,
    this.fit = BoxFit.fitWidth,
    this.loadingWidget,
    this.errorWidget,
    this.height,
    this.width,
    this.httpHeaders,
    this.onImageLoaded,
    this.cacheHeight,
    this.cacheWidth,
    this.logType = ReportType.warning,
  });

  final String url;
  final FilterQuality filterQuality;
  final BoxFit fit;
  final Widget? loadingWidget;
  final Widget? errorWidget;
  final double? height;
  final double? width;
  final int? cacheHeight;
  final int? cacheWidth;
  final Map<String, String>? httpHeaders;
  final Function(ImageProvider imageProvider)? onImageLoaded;
  final ReportType logType;

  @override
  Widget build(BuildContext context) {
    final errorWidget = Center(
      child:
          this.errorWidget ??
          Icon(
            Iconz.imageMissing,
            size: height != null ? height! * 0.7 : null,
            color: context.theme.hintColor,
          ),
    );

    if (url.isEmpty ||
        FailedImageUrls.contains(url) ||
        (Uri.tryParse(url)?.host.isEmpty ?? false))
      return errorWidget;

    final dpr = MediaQuery.maybeDevicePixelRatioOf(context) ?? 2.0;
    const maxDecodeDimension = 1024;

    final effectiveWidth =
        width ??
        (fit == BoxFit.cover || fit == BoxFit.fill || fit == BoxFit.fitHeight
            ? height
            : null);
    final effectiveHeight =
        height ??
        (fit == BoxFit.cover || fit == BoxFit.fill || fit == BoxFit.fitWidth
            ? width
            : null);

    final int? calculatedCacheWidth = effectiveWidth != null
        ? (effectiveWidth * dpr).round()
        : null;
    final int? calculatedCacheHeight = effectiveHeight != null
        ? (effectiveHeight * dpr).round()
        : null;

    final int? effectiveCacheWidth = (cacheWidth ?? calculatedCacheWidth)
        ?.clamp(1, maxDecodeDimension);
    final int? effectiveCacheHeight = (cacheHeight ?? calculatedCacheHeight)
        ?.clamp(1, maxDecodeDimension);

    final memWidth =
        effectiveCacheWidth ??
        (effectiveCacheHeight == null ? maxDecodeDimension : null);
    final memHeight =
        effectiveCacheHeight ??
        (effectiveCacheWidth == null ? maxDecodeDimension : null);

    return CachedNetworkImage(
      cacheManager: appImageCacheManager,
      imageUrl: url,
      height: height,
      width: width,
      memCacheHeight: memHeight,
      memCacheWidth: memWidth,
      maxWidthDiskCache: maxDecodeDimension,
      maxHeightDiskCache: maxDecodeDimension,
      fit: fit,
      filterQuality: filterQuality,
      httpHeaders: httpHeaders,
      imageBuilder: (context, imageProvider) {
        if (onImageLoaded != null) {
          WidgetsBinding.instance.addPostFrameCallback(
            (_) => onImageLoaded?.call(imageProvider),
          );
        }
        return Image(
          image: imageProvider,
          height: height,
          width: width,
          fit: fit,
          filterQuality: filterQuality,
        );
      },
      placeholder: (context, url) {
        if (loadingWidget != null) return loadingWidget!;
        final spinnerSize = height != null
            ? (height! * 0.5).clamp(A.defaultSpacing, A.extraBigSpacing)
            : A.bigSpacing;
        return Center(
          child: SizedBox.square(
            dimension: spinnerSize,
            child: const Progress(strokeWidth: 2),
          ),
        );
      },
      unsupportedImageBuilder: (context, url, _) {
        if (url.isNotEmpty) {
          FailedImageUrls.add(url);
        }
        return errorWidget;
      },
      errorBuilder: (context, error, _) {
        final statusCode = switch (error) {
          final HttpExceptionWithStatus e => e.statusCode,
          final NetworkImageLoadException e => e.statusCode,
          _ => null,
        };
        final message = switch (statusCode) {
          403 => 'Access forbidden to the resource.',
          404 => 'Resource not found at $url.',
          500 => 'Server error occurred while fetching the image.',
          final int code => 'Failed to load image: HTTP $code.',
          null => 'Unknown error occurred: $error',
        };
        Logger.r(
          'Failed to load image: $url, error: $message',
          trace: null,
          tag: '$SafeNetworkImage',
          reportType: logType,
        );
        if (url.isNotEmpty) {
          FailedImageUrls.add(url);
        }
        return errorWidget;
      },
    );
  }
}
