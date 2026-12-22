import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../common/logging.dart';

final class MusicPodRiverpodObserver extends ProviderObserver {
  const MusicPodRiverpodObserver();

  @override
  void didAddProvider(ProviderObserverContext context, Object? value) {
    Logger.o(
      tag: context.provider.name ?? '${context.provider.runtimeType}',
      created: true,
    );
  }

  @override
  void didDisposeProvider(ProviderObserverContext context) {
    Logger.o(
      tag: context.provider.name ?? '${context.provider.runtimeType}',
      created: false,
    );
  }

  @override
  void providerDidFail(
    ProviderObserverContext context,
    Object error,
    StackTrace stackTrace,
  ) {
    Logger.e(
      error,
      trace: stackTrace,
      tag: context.provider.name ?? '${context.provider.runtimeType}',
    );
  }
}
