// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'radio_tag_stations_manager.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(RadioTagStationsManager)
final radioTagStationsManagerProvider = RadioTagStationsManagerFamily._();

final class RadioTagStationsManagerProvider
    extends $AsyncNotifierProvider<RadioTagStationsManager, List<Audio>> {
  RadioTagStationsManagerProvider._({
    required RadioTagStationsManagerFamily super.from,
    required (String, {int limit}) super.argument,
  }) : super(
         retry: null,
         name: r'radioTagStationsManagerProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$radioTagStationsManagerHash();

  @override
  String toString() {
    return r'radioTagStationsManagerProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  RadioTagStationsManager create() => RadioTagStationsManager();

  @override
  bool operator ==(Object other) {
    return other is RadioTagStationsManagerProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$radioTagStationsManagerHash() =>
    r'9249cee8fb23e31b7a8c61b5cf94ddcdc1d9f376';

final class RadioTagStationsManagerFamily extends $Family
    with
        $ClassFamilyOverride<
          RadioTagStationsManager,
          AsyncValue<List<Audio>>,
          List<Audio>,
          FutureOr<List<Audio>>,
          (String, {int limit})
        > {
  RadioTagStationsManagerFamily._()
    : super(
        retry: null,
        name: r'radioTagStationsManagerProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  RadioTagStationsManagerProvider call(
    String tag, {
    int limit = RadioTagStationsManager.defaultLimit,
  }) => RadioTagStationsManagerProvider._(
    argument: (tag, limit: limit),
    from: this,
  );

  @override
  String toString() => r'radioTagStationsManagerProvider';
}

abstract class _$RadioTagStationsManager extends $AsyncNotifier<List<Audio>> {
  late final _$args = ref.$arg as (String, {int limit});
  String get tag => _$args.$1;
  int get limit => _$args.limit;

  FutureOr<List<Audio>> build(
    String tag, {
    int limit = RadioTagStationsManager.defaultLimit,
  });
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<List<Audio>>, List<Audio>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<List<Audio>>, List<Audio>>,
              AsyncValue<List<Audio>>,
              Object?,
              Object?
            >;
    return element.handleCreate(
      ref,
      () => build(_$args.$1, limit: _$args.limit),
    );
  }
}
