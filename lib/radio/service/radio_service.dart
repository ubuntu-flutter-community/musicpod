import 'dart:async';
import 'dart:math';

import 'package:basic_utils/basic_utils.dart';
import 'package:collection/collection.dart';
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:radio_browser_api/radio_browser_api.dart';

import '../../common/data/audio.dart';
import '../../common/logging.dart';
import '../../extensions/object_x.dart';
import '../persistence/radio_dao.dart';
import '../data/radio_exceptions.dart';

@lazySingleton
class RadioService {
  RadioService({required RadioDao dao}) : _dao = dao {
    Logger.o(tag: '$RadioService');
  }

  final RadioDao _dao;

  static const _kRadioBrowserBaseUrl = 'all.api.radio-browser.info';

  RadioBrowserApi? _radioBrowserApi;

  final List<String> _hosts = [];

  Future<String?> connectToServer({
    List<String>? newHosts,
    Set<String> excludeHosts = const {},
  }) async {
    if (_radioBrowserApi?.host != null) {
      return _radioBrowserApi?.host;
    }

    if (newHosts != null) {
      _hosts
        ..clear()
        ..addAll(newHosts);
    } else if (_hosts.isEmpty) {
      _hosts.addAll(
        await _findHosts().timeout(
          FindRadioBrowserHostsTimeoutException.timeoutDuration,
          onTimeout: () {
            throw FindRadioBrowserHostsTimeoutException();
          },
        ),
      );
    }

    // Radio Browser recommends picking a random host to distribute load.
    var pool = _hosts.where((h) => !excludeHosts.contains(h)).toList();
    if (pool.isEmpty) {
      pool = List<String>.from(_hosts);
    }
    pool.shuffle(Random());

    Object? lastError;
    for (final host in pool) {
      try {
        await _verifyHost(host);
        _radioBrowserApi = RadioBrowserApi.fromHost(host);
        return _radioBrowserApi?.host;
      } catch (e, s) {
        lastError = e;
        e.logError(
          'RadioBrowser host $host unreachable',
          tag: '$RadioService',
          trace: s,
        );
      }
    }

    _radioBrowserApi = null;
    throw RadioBrowserServerUnavailableException(lastError?.toString());
  }

  Future<void> _verifyHost(String host) async {
    final dio = Dio(
      BaseOptions(
        connectTimeout: const Duration(seconds: 5),
        receiveTimeout: const Duration(seconds: 5),
      ),
    );
    try {
      final response = await dio.get<Object?>(
        Uri(scheme: 'https', host: host, path: '/json/stats').toString(),
      );
      if (response.statusCode != 200 || response.data is! Map) {
        throw RadioBrowserServerUnavailableException(
          'Host $host returned HTTP ${response.statusCode}',
        );
      }
    } finally {
      dio.close();
    }
  }

  /// Runs a Radio Browser API [request], retrying on a different host when the
  /// selected node returns a non-JSON error body (e.g. "no available server").
  /// The connected, non-null [RadioBrowserApi] is passed to [request].
  Future<T> _withServerRetry<T>(
    Future<T> Function(RadioBrowserApi api) request, {
    int maxAttempts = 3,
  }) async {
    final excluded = <String>{};
    Object? lastError;
    for (var attempt = 0; attempt < maxAttempts; attempt++) {
      await connectToServer(excludeHosts: excluded);
      final api = _radioBrowserApi;
      if (api == null) {
        throw RadioBrowserApiNotConnectedException();
      }
      try {
        return await request(api).timeout(const Duration(seconds: 8));
      } on FormatException catch (e) {
        lastError = e;
        excluded.add(api.host);
        if (identical(_radioBrowserApi, api)) {
          _radioBrowserApi = null;
        }
      } on TimeoutException catch (e) {
        lastError = e;
        excluded.add(api.host);
        if (identical(_radioBrowserApi, api)) {
          _radioBrowserApi = null;
        }
      }
    }
    throw RadioBrowserServerUnavailableException(lastError?.toString());
  }

  Future<List<String>> _findHosts() async {
    final hosts = <String>[];
    try {
      final records = await DnsUtils.lookupRecord(
        _kRadioBrowserBaseUrl,
        RRecordType.A,
      );
      if (records == null || records.isEmpty) {
        return [];
      }

      for (RRecord record in records) {
        final reverse = await DnsUtils.reverseDns(record.data);
        for (RRecord r in reverse ?? <RRecord>[]) {
          hosts.add(r.data.replaceAll('info.', 'info'));
        }
      }
    } on Exception {
      throw LookUpRadioBrowserHostsException();
    }
    return hosts;
  }

  Future<Audio?> getAudioByUUID(String uuid, {required bool fromDBOnly}) async {
    final stationFromDb = await _dao.getStationByUuid(uuid);
    if (stationFromDb != null) {
      Logger.i(
        'Station with uuid $uuid found in local database, returning it.',
        tag: '$RadioService',
      );
      return Audio.fromStation(stationFromDb);
    }

    if (fromDBOnly) {
      Logger.i(
        'Station with uuid $uuid not found in local database, returning null.',
        tag: '$RadioService',
      );
      return null;
    }

    return _withServerRetry((api) async {
      final response = await api.getStationsByUUID(uuids: [uuid]);
      if (response.items.isEmpty) {
        return null;
      }
      final station = response.items.first;
      return Audio.fromStation(station);
    });
  }

  Future<String?> getStationNameByUUID(String uuid) async =>
      _dao.getStationNameByUuid(uuid);

  Future<String?> getStationImageByUUID(String uuid) async =>
      _dao.getStationImageByUuid(uuid);

  Future<Audio?> getAudioByUrl(String url) => _withServerRetry((api) async {
    final response = await api.getStationsByUrl(url: url);
    final station = response.items.firstOrNull;

    if (station != null) {
      final audio = Audio.fromStation(station);
      await _dao.insertStarredStation(audio);
      return audio;
    }
    return null;
  });

  static const radioSearchMaxLimit = 300;

  Future<List<Audio>?> search({
    String? country,
    String? name,
    String? state,
    String? tag,
    String? language,
    required int limit,
  }) async {
    final parameters = InputParameters(
      hidebroken: true,
      order: 'stationcount',
      limit: limit > radioSearchMaxLimit ? radioSearchMaxLimit : limit,
    );

    return _withServerRetry((api) async {
      RadioBrowserListResponse<Station>? _response;

      if (name?.isEmpty == false) {
        _response = await api.getStationsByName(
          name: name!,
          parameters: parameters,
        );
      } else if (country?.isEmpty == false) {
        _response = await api.getStationsByCountry(
          country: country!,
          parameters: parameters,
        );
      } else if (tag?.isEmpty == false) {
        _response = await api.getStationsByTag(
          tag: tag!,
          parameters: parameters,
        );
      } else if (state?.isEmpty == false) {
        _response = await api.getStationsByState(
          state: state!,
          parameters: parameters,
        );
      } else if (language?.isEmpty == false) {
        _response = await api.getStationsByLanguage(
          language: language!,
          parameters: parameters,
        );
      }
      return (_response?.items ?? []).map((e) => Audio.fromStation(e)).toList();
    });
  }

  Future<List<Tag>> loadTags({String? filter, int? limit}) async {
    RadioBrowserListResponse<Tag> response;

    try {
      response = await _withServerRetry(
        (api) => api
            .getTags(
              filter: filter,
              parameters: InputParameters(
                hidebroken: true,
                limit: limit ?? 5000,
                order: 'stationcount',
                reverse: true,
              ),
            )
            .timeout(
              LoadTagsTimeoutException.timeoutDuration,
              onTimeout: () {
                throw LoadTagsTimeoutException();
              },
            ),
      );
    } on Exception catch (e, s) {
      Logger.e(e, trace: s, tag: '$RadioService');
      throw LoadTagsFailedException(e.toString());
    }

    return response.items;
  }

  Future<void> clickStation(String uuid) async {
    try {
      await _withServerRetry((api) => api.clickStation(uuid: uuid));
      Logger.i('Station clicked: $uuid', tag: '$RadioService');
    } on Exception catch (e, s) {
      Logger.e(e, trace: s, tag: '$RadioService');
    }
  }

  final noNumbers = RegExp(r'^[^0-9]+$');
  Future<Audio?> findSimilarStation(Audio audio) async {
    final searchTags = audio.tags?.where((e) => noNumbers.hasMatch(e));
    if (searchTags == null || searchTags.isEmpty) {
      return null;
    }
    Audio? maybe;
    int tries = audio.tags!.length;
    do {
      maybe =
          (await search(
                limit: 500,
                tag: searchTags.elementAt(Random().nextInt(searchTags.length)),
              ))
              ?.where(
                (e) => _areTagsSimilar(
                  stationTags: searchTags,
                  otherTags: (e.tags ?? []).where((e) => noNumbers.hasMatch(e)),
                ),
              )
              .lastWhereOrNull((e) => e.uuid != audio.uuid);

      tries--;
    } while (tries > 0 && (maybe == null || audio == maybe));

    return maybe;
  }

  bool _areTagsSimilar({
    required Iterable<String> stationTags,
    required Iterable<String> otherTags,
  }) {
    final matches = <String>{};
    for (var tag in stationTags.map((e) => e.toLowerCase().trim()).toList()) {
      if (otherTags.contains(tag.toLowerCase().trim())) {
        matches.add(tag);
      }
    }

    return switch (stationTags.length) {
      1 || 2 || 3 => matches.isNotEmpty,
      4 || 5 || 6 || 7 || 8 || 9 || 10 => matches.length >= 2,
      _ => matches.length >= 3,
    };
  }

  // ── Starred stations ──

  Future<Set<String>> getStarredStations() => _dao.getStarredStations();

  Future<bool> toggleStarredStation(Audio audio) async {
    if (audio.uuid == null) {
      Logger.i(
        'Cannot toggle starred station with null uuid.',
        tag: '$RadioService',
      );
      return false;
    }

    if (await getStarredStations().then(
      (uuids) => uuids.contains(audio.uuid!),
    )) {
      await _dao.deleteStarredStation(audio.uuid!);
      return false;
    } else {
      await _dao.insertStarredStation(audio);
      return true;
    }
  }

  // ── Fav radio tags ──

  Future<Set<String>> getFavRadioTags() => _dao.getFavRadioTags();

  Future<void> toggleFavRadioTag(String name) async {
    final favTags = await getFavRadioTags();
    if (favTags.contains(name)) {
      await _dao.deleteFavoriteRadioTag(name);
    } else {
      await _dao.insertFavoriteRadioTag(name);
    }
  }

  Future<void> wipeRadioLibrary() => _dao.deleteRadioTables();

  Future<bool> isStarredStation(String pageId) => _dao.isStationStarred(pageId);

  Future<void> addStarredStations(List<String> starredStations) =>
      _dao.insertStarredStations(starredStations);
}
