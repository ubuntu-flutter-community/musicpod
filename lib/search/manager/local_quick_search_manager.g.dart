// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'local_quick_search_manager.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(LocalQuickSearchManager)
final localQuickSearchManagerProvider = LocalQuickSearchManagerFamily._();

final class LocalQuickSearchManagerProvider
    extends
        $AsyncNotifierProvider<LocalQuickSearchManager, LocalSearchResult?> {
  LocalQuickSearchManagerProvider._({
    required LocalQuickSearchManagerFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'localQuickSearchManagerProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$localQuickSearchManagerHash();

  @override
  String toString() {
    return r'localQuickSearchManagerProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  LocalQuickSearchManager create() => LocalQuickSearchManager();

  @override
  bool operator ==(Object other) {
    return other is LocalQuickSearchManagerProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$localQuickSearchManagerHash() =>
    r'7cdc3bb7fb4126aac72534f56a19972799887837';

final class LocalQuickSearchManagerFamily extends $Family
    with
        $ClassFamilyOverride<
          LocalQuickSearchManager,
          AsyncValue<LocalSearchResult?>,
          LocalSearchResult?,
          FutureOr<LocalSearchResult?>,
          String
        > {
  LocalQuickSearchManagerFamily._()
    : super(
        retry: null,
        name: r'localQuickSearchManagerProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  LocalQuickSearchManagerProvider call(String query) =>
      LocalQuickSearchManagerProvider._(argument: query, from: this);

  @override
  String toString() => r'localQuickSearchManagerProvider';
}

abstract class _$LocalQuickSearchManager
    extends $AsyncNotifier<LocalSearchResult?> {
  late final _$args = ref.$arg as String;
  String get query => _$args;

  FutureOr<LocalSearchResult?> build(String query);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref as $Ref<AsyncValue<LocalSearchResult?>, LocalSearchResult?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<LocalSearchResult?>, LocalSearchResult?>,
              AsyncValue<LocalSearchResult?>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}
