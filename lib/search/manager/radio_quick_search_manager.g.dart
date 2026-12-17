// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'radio_quick_search_manager.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(RadioQuickSearchManager)
final radioQuickSearchManagerProvider = RadioQuickSearchManagerFamily._();

final class RadioQuickSearchManagerProvider
    extends $AsyncNotifierProvider<RadioQuickSearchManager, List<Audio>> {
  RadioQuickSearchManagerProvider._({
    required RadioQuickSearchManagerFamily super.from,
    required (String, {int limit}) super.argument,
  }) : super(
         retry: null,
         name: r'radioQuickSearchManagerProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$radioQuickSearchManagerHash();

  @override
  String toString() {
    return r'radioQuickSearchManagerProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  RadioQuickSearchManager create() => RadioQuickSearchManager();

  @override
  bool operator ==(Object other) {
    return other is RadioQuickSearchManagerProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$radioQuickSearchManagerHash() =>
    r'd8f0caf457226acb5065358e6178a019d0039e60';

final class RadioQuickSearchManagerFamily extends $Family
    with
        $ClassFamilyOverride<
          RadioQuickSearchManager,
          AsyncValue<List<Audio>>,
          List<Audio>,
          FutureOr<List<Audio>>,
          (String, {int limit})
        > {
  RadioQuickSearchManagerFamily._()
    : super(
        retry: null,
        name: r'radioQuickSearchManagerProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  RadioQuickSearchManagerProvider call(
    String query, {
    int limit = RadioQuickSearchManager.quickLimit,
  }) => RadioQuickSearchManagerProvider._(
    argument: (query, limit: limit),
    from: this,
  );

  @override
  String toString() => r'radioQuickSearchManagerProvider';
}

abstract class _$RadioQuickSearchManager extends $AsyncNotifier<List<Audio>> {
  late final _$args = ref.$arg as (String, {int limit});
  String get query => _$args.$1;
  int get limit => _$args.limit;

  FutureOr<List<Audio>> build(
    String query, {
    int limit = RadioQuickSearchManager.quickLimit,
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
