// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'podcast_quick_search_manager.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(PodcastQuickSearchManager)
final podcastQuickSearchManagerProvider = PodcastQuickSearchManagerFamily._();

final class PodcastQuickSearchManagerProvider
    extends $AsyncNotifierProvider<PodcastQuickSearchManager, SearchResult?> {
  PodcastQuickSearchManagerProvider._({
    required PodcastQuickSearchManagerFamily super.from,
    required (String, {int limit}) super.argument,
  }) : super(
         retry: null,
         name: r'podcastQuickSearchManagerProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$podcastQuickSearchManagerHash();

  @override
  String toString() {
    return r'podcastQuickSearchManagerProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  PodcastQuickSearchManager create() => PodcastQuickSearchManager();

  @override
  bool operator ==(Object other) {
    return other is PodcastQuickSearchManagerProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$podcastQuickSearchManagerHash() =>
    r'1a9c15309df55a8b677c30700234f1377e43de49';

final class PodcastQuickSearchManagerFamily extends $Family
    with
        $ClassFamilyOverride<
          PodcastQuickSearchManager,
          AsyncValue<SearchResult?>,
          SearchResult?,
          FutureOr<SearchResult?>,
          (String, {int limit})
        > {
  PodcastQuickSearchManagerFamily._()
    : super(
        retry: null,
        name: r'podcastQuickSearchManagerProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  PodcastQuickSearchManagerProvider call(
    String query, {
    int limit = PodcastQuickSearchManager.quickLimit,
  }) => PodcastQuickSearchManagerProvider._(
    argument: (query, limit: limit),
    from: this,
  );

  @override
  String toString() => r'podcastQuickSearchManagerProvider';
}

abstract class _$PodcastQuickSearchManager
    extends $AsyncNotifier<SearchResult?> {
  late final _$args = ref.$arg as (String, {int limit});
  String get query => _$args.$1;
  int get limit => _$args.limit;

  FutureOr<SearchResult?> build(
    String query, {
    int limit = PodcastQuickSearchManager.quickLimit,
  });
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<SearchResult?>, SearchResult?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<SearchResult?>, SearchResult?>,
              AsyncValue<SearchResult?>,
              Object?,
              Object?
            >;
    return element.handleCreate(
      ref,
      () => build(_$args.$1, limit: _$args.limit),
    );
  }
}
