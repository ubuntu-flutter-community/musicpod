import 'dart:io';

import 'package:cached_network_image_ce/cached_network_image.dart'
    show ConnectionParameters;
// `DefaultCacheManager.cacheDirectoryProvider` is dart:io-only and omitted from
// the package's platform stub, so we import the IO implementation directly.
// ignore: implementation_imports
import 'package:cached_network_image_ce/src/cache/default_cache_manager.dart';

import 'persistence_utils.dart';

final appImageCacheManager = DefaultCacheManager(
  stalePeriod: const Duration(days: 1),
  maxNrOfCacheObjects: 100,
  cacheDirectoryProvider: () async => Directory(await getWorkingDir()),
  connectionParameters: ConnectionParameters(
    connectionTimeout: const Duration(seconds: 10),
    requestTimeout: const Duration(seconds: 30),
  ),
);
