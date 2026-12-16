// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'podcast_charts_manager.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(PodcastChartsFilterManager)
final podcastChartsFilterManagerProvider =
    PodcastChartsFilterManagerProvider._();

final class PodcastChartsFilterManagerProvider
    extends $NotifierProvider<PodcastChartsFilterManager, PodcastChartsFilter> {
  PodcastChartsFilterManagerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'podcastChartsFilterManagerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$podcastChartsFilterManagerHash();

  @$internal
  @override
  PodcastChartsFilterManager create() => PodcastChartsFilterManager();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PodcastChartsFilter value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PodcastChartsFilter>(value),
    );
  }
}

String _$podcastChartsFilterManagerHash() =>
    r'adcb3c2406da65db7842593cbed34837dd5bd4c2';

abstract class _$PodcastChartsFilterManager
    extends $Notifier<PodcastChartsFilter> {
  PodcastChartsFilter build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<PodcastChartsFilter, PodcastChartsFilter>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<PodcastChartsFilter, PodcastChartsFilter>,
              PodcastChartsFilter,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(PodcastChartsManager)
final podcastChartsManagerProvider = PodcastChartsManagerFamily._();

final class PodcastChartsManagerProvider
    extends $AsyncNotifierProvider<PodcastChartsManager, SearchResult?> {
  PodcastChartsManagerProvider._({
    required PodcastChartsManagerFamily super.from,
    required ({PodcastGenre? genre, int? limit}) super.argument,
  }) : super(
         retry: null,
         name: r'podcastChartsManagerProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$podcastChartsManagerHash();

  @override
  String toString() {
    return r'podcastChartsManagerProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  PodcastChartsManager create() => PodcastChartsManager();

  @override
  bool operator ==(Object other) {
    return other is PodcastChartsManagerProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$podcastChartsManagerHash() =>
    r'789036692cf5ef9b0c2a2ae0a32dbad6a1d017e2';

final class PodcastChartsManagerFamily extends $Family
    with
        $ClassFamilyOverride<
          PodcastChartsManager,
          AsyncValue<SearchResult?>,
          SearchResult?,
          FutureOr<SearchResult?>,
          ({PodcastGenre? genre, int? limit})
        > {
  PodcastChartsManagerFamily._()
    : super(
        retry: null,
        name: r'podcastChartsManagerProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  PodcastChartsManagerProvider call({PodcastGenre? genre, int? limit}) =>
      PodcastChartsManagerProvider._(
        argument: (genre: genre, limit: limit),
        from: this,
      );

  @override
  String toString() => r'podcastChartsManagerProvider';
}

abstract class _$PodcastChartsManager extends $AsyncNotifier<SearchResult?> {
  late final _$args = ref.$arg as ({PodcastGenre? genre, int? limit});
  PodcastGenre? get genre => _$args.genre;
  int? get limit => _$args.limit;

  FutureOr<SearchResult?> build({PodcastGenre? genre, int? limit});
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
      () => build(genre: _$args.genre, limit: _$args.limit),
    );
  }
}
