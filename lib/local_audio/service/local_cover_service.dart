import 'dart:async';
import 'dart:io';

import 'package:audio_metadata_reader/audio_metadata_reader.dart';
import 'package:cached_network_image_ce/cached_network_image.dart';
import 'package:collection/collection.dart';
import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import 'package:path/path.dart' as p;

import '../../common/data/audio.dart';
import '../../common/logging.dart';
import '../../common/util/failed_image_urls.dart';
import '../../common/util/image_cache_manager.dart';
import '../../extensions/media_file_x.dart';
import '../../extensions/platform_x.dart';
import '../../extensions/string_x.dart';
import '../persistence/local_audio_dao.dart';

@lazySingleton
class LocalCoverService {
  final LocalAudioDao _dao;
  final BaseCacheManager _cacheManager;

  LocalCoverService({
    required LocalAudioDao dao,
    @ignoreParam BaseCacheManager? cacheManager,
  }) : _dao = dao,
       _cacheManager = cacheManager ?? appImageCacheManager;

  Future<Uint8List?> getCover({required int albumId}) async {
    // Check database
    final dbCover = await _getFromDb(albumId);
    if (dbCover != null) {
      return dbCover;
    }

    final path = await _dao.findPathOfFirstTrackInAlbum(albumId);
    if (path == null) return null;

    final file = File(path);
    if (file.existsSync() && file.isPlayable) {
      Uint8List? bytesFromMetadata;

      try {
        bytesFromMetadata = await compute(_readCoverFromFile, path);

        if (bytesFromMetadata == null) {
          final maybeImageInFolder = _getImageInFolder(file);
          if (maybeImageInFolder != null) {
            bytesFromMetadata = File(maybeImageInFolder).readAsBytesSync();
          }
        }
      } on Exception catch (e, s) {
        Logger.e(e, trace: s, tag: '$LocalCoverService');
      }

      if (bytesFromMetadata == null) return null;

      await _dao.addAlbumCover(albumId, bytesFromMetadata);
      return bytesFromMetadata;
    }
    return null;
  }

  Future<Uint8List?> _getFromDb(int albumId) => _dao.getAlbumCover(albumId);

  String? _getImageInFolder(File file) =>
      _commonCoverInFolderNames.firstWhereOrNull(
        (e) => _maybeImageInFolderExists(file: file, suffix: e),
      ) ??
      _commonCoverInFolderNames
          .map((e) => e.capitalized)
          .toList()
          .firstWhereOrNull(
            (e) => _maybeImageInFolderExists(file: file, suffix: e),
          );

  static const _commonCoverInFolderNames = [
    'front.jpg',
    'front.png',
    'front.jpeg',
    'cover.jpg',
    'cover.png',
    'cover.jpeg',
    'album.jpg',
    'album.png',
    'album.jpeg',
    'back.jpg',
    'back.png',
    'back.jpeg',
  ];

  bool _maybeImageInFolderExists({
    required File file,
    required String suffix,
  }) => File(p.join(file.parent.path, suffix)).existsSync();

  Future<Uri?> createMediaControlsArtUri({Audio? audio}) async {
    final remoteUrl = audio?.imageUrl ?? audio?.albumArtUrl;
    if (remoteUrl != null) {
      return _resolveRemoteArtUri(remoteUrl);
    }

    if (audio?.canHaveLocalCover == true && File(audio!.path!).existsSync()) {
      return _resolveLocalArtUri(audio);
    }

    return null;
  }

  Future<Uri?> _resolveLocalArtUri(Audio audio) async {
    final albumId = audio.albumDbId!;
    final cacheKey = 'local_album_$albumId';
    final cached = await _cacheManager.getFileFromCache(cacheKey);
    if (cached != null) {
      return Uri.file(cached.file.path, windows: isWindows);
    }

    final newData = await getCover(albumId: albumId);
    if (newData == null) return null;

    final file = await _cacheManager.putFile(
      cacheKey,
      newData,
      key: cacheKey,
      fileExtension: 'png',
    );
    return Uri.file(file.path, windows: isWindows);
  }

  Future<Uri?> _resolveRemoteArtUri(String url) async {
    if (FailedImageUrls.contains(url)) return null;

    final uri = Uri.tryParse(url);
    if (uri == null || !uri.hasScheme || uri.host.isEmpty) return null;

    if (uri.scheme != 'http' && uri.scheme != 'https') return uri;

    return _cacheRemoteArt(url);
  }

  Future<Uri?> _cacheRemoteArt(String url) async {
    try {
      await for (final response in _cacheManager.getFileStream(
        url,
        withProgress: false,
      )) {
        if (response is FileInfo) {
          return Uri.file(response.file.path, windows: isWindows);
        }
      }
    } on HttpExceptionWithStatus catch (e) {
      FailedImageUrls.add(url);
      if (e.statusCode != 404) {
        Logger.w(
          'Failed to load media controls art ($url): HTTP ${e.statusCode}',
          tag: '$LocalCoverService',
        );
      }
    } on Exception catch (e) {
      FailedImageUrls.add(url);
      Logger.w(
        'Failed to load media controls art ($url): $e',
        tag: '$LocalCoverService',
      );
    }

    return null;
  }
}

Uint8List? _readCoverFromFile(String path) {
  final metadata = readMetadata(File(path), getImage: true);
  return metadata.pictures
      .firstWhereOrNull(
        (e) =>
            (e.bytes.isNotEmpty && e.pictureType == PictureType.coverFront) ||
            e.bytes.isNotEmpty,
      )
      ?.bytes;
}
