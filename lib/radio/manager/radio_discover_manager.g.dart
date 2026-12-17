// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'radio_discover_manager.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(RadioDiscoverFilterManager)
final radioDiscoverFilterManagerProvider =
    RadioDiscoverFilterManagerProvider._();

final class RadioDiscoverFilterManagerProvider
    extends $NotifierProvider<RadioDiscoverFilterManager, RadioDiscoverFilter> {
  RadioDiscoverFilterManagerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'radioDiscoverFilterManagerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$radioDiscoverFilterManagerHash();

  @$internal
  @override
  RadioDiscoverFilterManager create() => RadioDiscoverFilterManager();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(RadioDiscoverFilter value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<RadioDiscoverFilter>(value),
    );
  }
}

String _$radioDiscoverFilterManagerHash() =>
    r'e2e24c72f7e29b1923938a9045aa840ae3811ae7';

abstract class _$RadioDiscoverFilterManager
    extends $Notifier<RadioDiscoverFilter> {
  RadioDiscoverFilter build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<RadioDiscoverFilter, RadioDiscoverFilter>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<RadioDiscoverFilter, RadioDiscoverFilter>,
              RadioDiscoverFilter,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(RadioDiscoverManager)
final radioDiscoverManagerProvider = RadioDiscoverManagerProvider._();

final class RadioDiscoverManagerProvider
    extends $AsyncNotifierProvider<RadioDiscoverManager, List<Audio>> {
  RadioDiscoverManagerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'radioDiscoverManagerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$radioDiscoverManagerHash();

  @$internal
  @override
  RadioDiscoverManager create() => RadioDiscoverManager();
}

String _$radioDiscoverManagerHash() =>
    r'12df5ff463eaaddf7527ee137c83d1b7e8dc7053';

abstract class _$RadioDiscoverManager extends $AsyncNotifier<List<Audio>> {
  FutureOr<List<Audio>> build();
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
    return element.handleCreate(ref, build);
  }
}
