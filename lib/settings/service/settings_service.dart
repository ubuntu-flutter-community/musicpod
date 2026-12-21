import 'dart:async';

import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../common/logging.dart';
import '../../extensions/platform_x.dart';
import '../data/settings_change.dart';
import '../data/shared_preferences_keys.dart';

@lazySingleton
class SettingsService {
  SettingsService({required SharedPreferences sharedPreferences})
    : _sharedPreferences = sharedPreferences;

  final SharedPreferences _sharedPreferences;

  final StreamController<SettingsChange> _changesController =
      StreamController<SettingsChange>.broadcast(sync: true);

  Stream<SettingsChange> get changes => _changesController.stream;

  void _emit(SettingsChange change) {
    if (!_changesController.isClosed) {
      _changesController.add(change);
    }
  }

  @disposeMethod
  void dispose() {
    _changesController.close();
  }

  String? getString(String key) {
    try {
      return _sharedPreferences.getString(key);
    } on Exception catch (e, s) {
      Logger.e(e, trace: s, tag: '$SettingsService');
      return null;
    }
  }

  bool? getBool(String key) {
    try {
      return _sharedPreferences.getBool(key);
    } on Exception catch (e, s) {
      Logger.e(e, trace: s, tag: '$SettingsService');
      return null;
    }
  }

  double? getDouble(String key) {
    try {
      return _sharedPreferences.getDouble(key);
    } on Exception catch (e, s) {
      Logger.e(e, trace: s, tag: '$SettingsService');
      return null;
    }
  }

  int? getInt(String key) {
    try {
      return _sharedPreferences.getInt(key);
    } on Exception catch (e, s) {
      Logger.e(e, trace: s, tag: '$SettingsService');
      return null;
    }
  }

  List<String>? getStringList(String key) {
    try {
      return _sharedPreferences.getStringList(key);
    } on Exception catch (e, s) {
      Logger.e(e, trace: s, tag: '$SettingsService');
      return null;
    }
  }

  /// Sets a value in the shared preferences.
  /// The value can be of type bool, String, int, double, or List<String>.
  /// Returns true if the value was successfully saved, if not, it returns false. If [throwOnError] is true, it will throw an exception on error.
  Future<bool> setValue(
    String key,
    dynamic value, {
    bool throwOnError = true,
  }) async {
    try {
      if (value == null) {
        final removed = await _sharedPreferences.remove(key);
        if (removed) {
          _emit(SettingsRemoveChange(key));
        }
        return removed;
      }
      final (success, change) = await switch (value) {
        (final bool v) =>
          _sharedPreferences
              .setBool(key, v)
              .then((ok) => (ok, SettingsBoolChange(key, v))),
        (final String v) =>
          _sharedPreferences
              .setString(key, v)
              .then((ok) => (ok, SettingsStringChange(key, v))),
        (final int v) =>
          _sharedPreferences
              .setInt(key, v)
              .then((ok) => (ok, SettingsIntChange(key, v))),
        (final double v) =>
          _sharedPreferences
              .setDouble(key, v)
              .then((ok) => (ok, SettingsDoubleChange(key, v))),
        (final List<String> v) =>
          _sharedPreferences
              .setStringList(key, v)
              .then(
                (ok) => (ok, SettingsStringListChange(key, List<String>.of(v))),
              ),
        _ => Future<(bool, SettingsChange)>.error(
          'Unsupported value type: ${value.runtimeType}',
        ),
      };
      if (success) {
        _emit(change);
      }
      return success;
    } on Exception catch (e, s) {
      Logger.e(e, trace: s, tag: '$SettingsService');
      return throwOnError ? Future.error(e) : false;
    }
  }

  Future<void> wipeAllSettings() async {
    final cleared = await _sharedPreferences.clear();
    if (cleared) {
      _emit(const SettingsClearChange());
    }
  }

  Future<String?> get downloadsDirOrDefault async =>
      getString(SPKeys.downloads) ?? await PlatformX.downloadsDefaultDir;
}
