// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'icy_metadata_manager.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(IcyMetadataManager)
final icyMetadataManagerProvider = IcyMetadataManagerProvider._();

final class IcyMetadataManagerProvider
    extends $NotifierProvider<IcyMetadataManager, IcyMetaData?> {
  IcyMetadataManagerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'icyMetadataManagerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$icyMetadataManagerHash();

  @$internal
  @override
  IcyMetadataManager create() => IcyMetadataManager();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(IcyMetaData? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<IcyMetaData?>(value),
    );
  }
}

String _$icyMetadataManagerHash() =>
    r'e8c32358dc948207242d3c86d2bbb1778f433fee';

abstract class _$IcyMetadataManager extends $Notifier<IcyMetaData?> {
  IcyMetaData? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<IcyMetaData?, IcyMetaData?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<IcyMetaData?, IcyMetaData?>,
              IcyMetaData?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
