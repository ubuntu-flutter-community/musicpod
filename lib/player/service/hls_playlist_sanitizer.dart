import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:path/path.dart' as p;

import '../../common/util/action_gate.dart';
import '../../extensions/object_x.dart';

/// Sanitizes HLS multivariant (`.m3u8`) playlists before passing them to
/// `media_kit` / `libmpv`.
///
/// German public broadcasters (ARD, BR, ZDF, etc.) include live WebVTT subtitle
/// tracks (`#EXT-X-MEDIA:TYPE=SUBTITLES`) whose segments frequently contain
/// only a header with no cues. FFmpeg's HLS demuxer loops indefinitely probing
/// those empty `.vtt` segments during `hls_read_header`, preventing video and
/// audio playback from starting.
///
/// When such a playlist is detected, this service strips the subtitle track
/// declarations, resolves relative URIs against the final redirected playlist
/// URL, and writes a temporary local `.m3u8` file for `libmpv` to open.
@lazySingleton
class HlsPlaylistSanitizer {
  HlsPlaylistSanitizer({required Dio dio}) : _dio = dio;

  final Dio _dio;
  final ActionGate _gate = ActionGate();

  // Keeps track of the currently used temporary `.m3u8` file so it stays on
  // disk while `libmpv` reads it asynchronously after `open()`, and is deleted
  // on the next track change, `stop()`, or `dispose()`.
  File? _activeTempFile;

  static const Duration _fetchTimeout = Duration(seconds: 4);

  static final RegExp _subtitleMediaLine = RegExp(
    r'^#EXT-X-MEDIA:(?:.*,)?TYPE=SUBTITLES(?:,|$)',
  );
  static final RegExp _subtitlesAttr = RegExp(
    r'(?<=:)SUBTITLES="[^"]*",?|,SUBTITLES="[^"]*"',
  );
  static final RegExp _tagUriAttr = RegExp(r'URI="([^"]+)"');

  /// Returns `true` when [url] is an HTTP(S) URL whose path ends in `.m3u8`.
  static bool isHlsUrl(String url) => switch (Uri.tryParse(url)) {
    Uri(scheme: 'http' || 'https', :final path) => path.toLowerCase().endsWith(
      '.m3u8',
    ),
    _ => false,
  };

  /// Strips `#EXT-X-MEDIA:TYPE=SUBTITLES` entries and resolves relative URIs
  /// against [baseUri].
  ///
  /// Returns `null` if [content] is not an HLS playlist or does not declare
  /// any subtitle media tracks (so callers can open the original URL directly).
  static String? sanitizeManifest(String content, Uri baseUri) {
    final normalized = content.startsWith('\uFEFF')
        ? content.substring(1)
        : content;
    if (!normalized.trimLeft().startsWith('#EXTM3U')) {
      return null;
    }

    final rawLines = LineSplitter.split(normalized).toList();
    if (!rawLines.any(_subtitleMediaLine.hasMatch)) {
      return null;
    }

    final output = [
      for (final line in rawLines)
        if (!_subtitleMediaLine.hasMatch(line)) _rewriteLine(line, baseUri),
    ];

    return '${output.join('\n')}\n';
  }

  static String _rewriteLine(String line, Uri baseUri) {
    if (line.startsWith('#')) {
      final withoutSubs = line.startsWith('#EXT-X-STREAM-INF:')
          ? line.replaceAll(_subtitlesAttr, '')
          : line;
      return withoutSubs.replaceAllMapped(
        _tagUriAttr,
        (match) => 'URI="${baseUri.resolve(match.group(1)!)}"',
      );
    }
    final trimmed = line.trim();
    return trimmed.isEmpty ? line : baseUri.resolve(trimmed).toString();
  }

  /// Resolves [url] to a local sanitized `.m3u8` `file://` URI when needed,
  /// or returns [url] unchanged if no sanitization is required, a newer call
  /// supersedes this one, or fetching fails.
  Future<String> resolvePlayableUri(String url, {Directory? tempDir}) async {
    if (!isHlsUrl(url)) {
      await cleanup();
      return url;
    }

    final result = await _gate.run<String?>(
      () => _fetchAndSanitize(url),
      mode: ActionMode.restart,
      beforeStart: _deleteActiveTempFile,
    );

    if (result case ActionCompleted(value: final sanitized?)) {
      final file = File(
        p.join(
          (tempDir ?? Directory.systemTemp).path,
          'musicpod_hls_${DateTime.now().microsecondsSinceEpoch}.m3u8',
        ),
      );
      await file.writeAsString(sanitized, flush: true);
      _activeTempFile = file;
      return file.uri.toString();
    }

    return url;
  }

  Future<String?> _fetchAndSanitize(String url) async {
    try {
      final response = await _dio
          .get<String>(
            url,
            options: Options(
              responseType: ResponseType.plain,
              sendTimeout: _fetchTimeout,
              receiveTimeout: _fetchTimeout,
            ),
          )
          .timeout(_fetchTimeout);

      final body = response.data;
      if (response.statusCode != 200 || body == null) {
        return null;
      }

      final baseUri = response.realUri.host.isNotEmpty
          ? response.realUri
          : Uri.parse(url);

      return sanitizeManifest(body, baseUri);
    } on Object catch (e, s) {
      e.logError(
        'Failed to sanitize HLS playlist: $url',
        tag: '$HlsPlaylistSanitizer',
        trace: s,
      );
      return null;
    }
  }

  /// Cancels any in-flight sanitization result and deletes any previously
  /// written temporary playlist file.
  Future<void> cleanup() =>
      _gate.run<void>(_deleteActiveTempFile, mode: ActionMode.restart);

  Future<void> _deleteActiveTempFile() async {
    final file = _activeTempFile;
    _activeTempFile = null;
    if (file == null) return;
    try {
      await file.delete();
    } on FileSystemException {
      // Best-effort cleanup of temp file.
    }
  }
}
