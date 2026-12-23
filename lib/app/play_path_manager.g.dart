// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'play_path_manager.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(PlayPathManager)
final playPathManagerProvider = PlayPathManagerProvider._();

final class PlayPathManagerProvider
    extends $AsyncNotifierProvider<PlayPathManager, String?> {
  PlayPathManagerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'playPathManagerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$playPathManagerHash();

  @$internal
  @override
  PlayPathManager create() => PlayPathManager();
}

String _$playPathManagerHash() => r'3acd73f4a3e94a043f4e9cfa7d89c5ba06cde131';

abstract class _$PlayPathManager extends $AsyncNotifier<String?> {
  FutureOr<String?> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<String?>, String?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<String?>, String?>,
              AsyncValue<String?>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
