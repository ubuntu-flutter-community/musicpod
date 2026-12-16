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
    required String super.argument,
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
        '($argument)';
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
    r'e5b36d1c2f26cd941d1746855519ea24e29bdca6';

final class PodcastQuickSearchManagerFamily extends $Family
    with
        $ClassFamilyOverride<
          PodcastQuickSearchManager,
          AsyncValue<SearchResult?>,
          SearchResult?,
          FutureOr<SearchResult?>,
          String
        > {
  PodcastQuickSearchManagerFamily._()
    : super(
        retry: null,
        name: r'podcastQuickSearchManagerProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  PodcastQuickSearchManagerProvider call(String query) =>
      PodcastQuickSearchManagerProvider._(argument: query, from: this);

  @override
  String toString() => r'podcastQuickSearchManagerProvider';
}

abstract class _$PodcastQuickSearchManager
    extends $AsyncNotifier<SearchResult?> {
  late final _$args = ref.$arg as String;
  String get query => _$args;

  FutureOr<SearchResult?> build(String query);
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
    return element.handleCreate(ref, () => build(_$args));
  }
}
