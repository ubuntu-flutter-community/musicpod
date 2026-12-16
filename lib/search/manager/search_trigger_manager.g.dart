// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'search_trigger_manager.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(SearchTriggerManager)
final searchTriggerManagerProvider = SearchTriggerManagerProvider._();

final class SearchTriggerManagerProvider
    extends $NotifierProvider<SearchTriggerManager, SearchTriggerState> {
  SearchTriggerManagerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'searchTriggerManagerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$searchTriggerManagerHash();

  @$internal
  @override
  SearchTriggerManager create() => SearchTriggerManager();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SearchTriggerState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SearchTriggerState>(value),
    );
  }
}

String _$searchTriggerManagerHash() =>
    r'208a9240f01965acc0965480266efecc530fbdfc';

abstract class _$SearchTriggerManager extends $Notifier<SearchTriggerState> {
  SearchTriggerState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<SearchTriggerState, SearchTriggerState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<SearchTriggerState, SearchTriggerState>,
              SearchTriggerState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
