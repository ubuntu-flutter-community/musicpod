import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:podcast_search/podcast_search.dart';

import '../app/app_config.dart';
import '../app/data/play_anywhere_bad_audios_exception.dart';
import '../common/data/app_exceptions.dart';
import '../common/logging.dart';
import '../common/view/audio_page_type.dart';
import '../l10n/app_localizations.dart';
import '../lyrics/data/online_lyrics_exceptions.dart';
import '../podcasts/data/podcast_exceptions.dart';
import '../radio/data/radio_exceptions.dart';
import '../search/data/search_timeout_exception.dart';

extension ObjectX on Object? {
  String localizedErrorMessage(
    AppLocalizations l10n, {
    String? title,
  }) => switch (this) {
    NetworkImageLoadException() => l10n.errorDetails(
      (this as NetworkImageLoadException).statusCode.toString(),
    ),
    FindRadioBrowserHostsTimeoutException() =>
      l10n.lookUpRadioBrowserHostsTimouted,
    LookUpRadioBrowserHostsException() => l10n.lookUpRadioBrowserHostsFailed,
    FindStationTimeoutException() => l10n.findStationsTimeoutMessage,
    RadioBrowserServerUnavailableException() =>
      l10n.radioBrowserServerUnavailable,
    RadioBrowserApiNotConnectedException() =>
      l10n.radioBrowserServerNotConnected,
    LoadTagsFailedException() => l10n.radioBrowserLoadingTagsFailed,
    LoadTagsTimeoutException() => l10n.radioBrowserLoadingTagsTimeouted,
    PodcastSearchNotSuccessfulException() => l10n.podcastSearchNotSuccessfull,
    FindEpisodesTimeoutException() => l10n.findEpisodesTimeoutMessage(
      title ?? l10n.podcast,
    ),
    PodcastFailedException() =>
      (this as PodcastFailedException).message.contains('host lookup')
          ? l10n.podcastFailedHostLookup
          : (this as PodcastFailedException).statusCode == 404
          ? l10n.podcastEpisodesNotFound
          : (this as PodcastFailedException).message,
    SearchTimeoutException() => l10n.searchTimeoutMessage,
    PlayAudiosByIdTimeoutException() => l10n.playingMediaTimedOut,
    FetchOnlineLyricsTimeoutException() =>
      l10n.fetchingLyricsOnlineTimeoutMessage,
    SocketException() => l10n.lookUpRadioBrowserHostsFailed,
    DioException() =>
      (this as DioException).error is SocketException
          ? l10n.appCanNotConnectToHost(
              AppConfig.appTitle,
              '${(this as DioException).requestOptions.uri.host}',
            )
          : (this as DioException).message ?? (this as DioException).toString(),
    PlayAnywhereBadAudiosException() => switch ((this
            as PlayAnywhereBadAudiosException)
        .result
        .param
        .audioPageType) {
      AudioPageType.playlist => l10n.emptyPlaylist,
      AudioPageType.album => l10n.albumNotFound,
      AudioPageType.radio => l10n.stationNotFound,
      AudioPageType.podcast => l10n.noPodcastFound,
      _ => l10n.nothingFound,
    },
    Exception() => (this as Exception).toString(),
    _ => this.toString(),
  };

  void logError(String context, {required String tag, StackTrace? trace}) {
    if (this case final DioException e) {
      final status = e.response?.statusCode;
      final isTransientNetworkError =
          e.error is SocketException ||
          e.error is HttpException ||
          e.error is TlsException;
      final detail = status != null
          ? 'HTTP $status'
          : (e.type == DioExceptionType.unknown && e.error != null)
          ? '${e.error.runtimeType}'
          : e.type.name;
      final isTransient =
          status == 404 ||
          status == 429 ||
          status == 502 ||
          status == 503 ||
          status == 504 ||
          isTransientNetworkError ||
          switch (e.type) {
            DioExceptionType.connectionTimeout ||
            DioExceptionType.sendTimeout ||
            DioExceptionType.receiveTimeout ||
            DioExceptionType.connectionError ||
            DioExceptionType.cancel => true,
            _ => false,
          };

      if (isTransient) {
        Logger.w('$context ($detail)', tag: tag);
      } else {
        final extra = e.message ?? e.error?.toString();
        Logger.e(
          '$context ($detail)${extra != null ? ': $extra' : ''}',
          trace: trace,
          tag: tag,
        );
      }
      return;
    }

    Logger.e(this, trace: trace, tag: tag);
  }
}
