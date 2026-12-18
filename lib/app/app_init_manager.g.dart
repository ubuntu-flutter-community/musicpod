// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_init_manager.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(AppInitManager)
final appInitManagerProvider = AppInitManagerProvider._();

final class AppInitManagerProvider
    extends $AsyncNotifierProvider<AppInitManager, void> {
  AppInitManagerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'appInitManagerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$appInitManagerHash();

  @$internal
  @override
  AppInitManager create() => AppInitManager();
}

String _$appInitManagerHash() => r'78bc6ea8860da8696e9100e0adca0e0ee4bccd3f';

abstract class _$AppInitManager extends $AsyncNotifier<void> {
  FutureOr<void> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<void>, void>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<void>, void>,
              AsyncValue<void>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
