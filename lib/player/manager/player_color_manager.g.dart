// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'player_color_manager.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(PlayerColorManager)
final playerColorManagerProvider = PlayerColorManagerProvider._();

final class PlayerColorManagerProvider
    extends $NotifierProvider<PlayerColorManager, Color?> {
  PlayerColorManagerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'playerColorManagerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$playerColorManagerHash();

  @$internal
  @override
  PlayerColorManager create() => PlayerColorManager();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Color? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Color?>(value),
    );
  }
}

String _$playerColorManagerHash() =>
    r'ea4026802850f8b746d3eedb98e356976f0cffaf';

abstract class _$PlayerColorManager extends $Notifier<Color?> {
  Color? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<Color?, Color?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<Color?, Color?>,
              Color?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
