// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_theme_manager.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(AppThemeManager)
final appThemeManagerProvider = AppThemeManagerProvider._();

final class AppThemeManagerProvider
    extends $NotifierProvider<AppThemeManager, AppThemeConfig> {
  AppThemeManagerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'appThemeManagerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$appThemeManagerHash();

  @$internal
  @override
  AppThemeManager create() => AppThemeManager();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AppThemeConfig value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AppThemeConfig>(value),
    );
  }
}

String _$appThemeManagerHash() => r'07a837b54a85e09eb35b1766a2822ba3cd6faaef';

abstract class _$AppThemeManager extends $Notifier<AppThemeConfig> {
  AppThemeConfig build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AppThemeConfig, AppThemeConfig>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AppThemeConfig, AppThemeConfig>,
              AppThemeConfig,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
