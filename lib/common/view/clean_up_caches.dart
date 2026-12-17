import 'package:flutter/rendering.dart';

import '../util/failed_image_urls.dart';
import '../util/image_cache_manager.dart';

/// Evicts all decoded textures from Flutter's in-memory image cache,
/// freeing RAM without touching cached image files on disk.
void clearInMemoryImageCache() {
  PaintingBinding.instance.imageCache
    ..clear()
    ..clearLiveImages();
}

/// Empties the on-disk cache used by CachedNetworkImage.
Future<void> clearDiskImageCache() => appImageCacheManager.emptyCache();

/// Evicts the in-memory image cache and empties the on-disk cache.
Future<void> clearNetworkImageCache() async {
  clearInMemoryImageCache();
  FailedImageUrls.clear();
  await clearDiskImageCache();
}
