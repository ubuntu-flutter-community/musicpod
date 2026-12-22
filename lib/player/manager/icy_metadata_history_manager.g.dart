// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'icy_metadata_history_manager.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(IcyMetadataHistoryManager)
final icyMetadataHistoryManagerProvider = IcyMetadataHistoryManagerProvider._();

final class IcyMetadataHistoryManagerProvider
    extends
        $NotifierProvider<IcyMetadataHistoryManager, Map<String, IcyMetaData>> {
  IcyMetadataHistoryManagerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'icyMetadataHistoryManagerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$icyMetadataHistoryManagerHash();

  @$internal
  @override
  IcyMetadataHistoryManager create() => IcyMetadataHistoryManager();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Map<String, IcyMetaData> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Map<String, IcyMetaData>>(value),
    );
  }
}

String _$icyMetadataHistoryManagerHash() =>
    r'c89ec8d52654f724a4e689de4cf24c89c6e61199';

abstract class _$IcyMetadataHistoryManager
    extends $Notifier<Map<String, IcyMetaData>> {
  Map<String, IcyMetaData> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref as $Ref<Map<String, IcyMetaData>, Map<String, IcyMetaData>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<Map<String, IcyMetaData>, Map<String, IcyMetaData>>,
              Map<String, IcyMetaData>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
