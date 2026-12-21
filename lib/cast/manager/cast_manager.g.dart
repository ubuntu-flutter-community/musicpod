// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cast_manager.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(CastManager)
final castManagerProvider = CastManagerProvider._();

final class CastManagerProvider
    extends $NotifierProvider<CastManager, CastState> {
  CastManagerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'castManagerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$castManagerHash();

  @$internal
  @override
  CastManager create() => CastManager();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(CastState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<CastState>(value),
    );
  }
}

String _$castManagerHash() => r'292ceed63b519ab3f2a2868b3d1c42ac0992a12e';

abstract class _$CastManager extends $Notifier<CastState> {
  CastState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<CastState, CastState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<CastState, CastState>,
              CastState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
