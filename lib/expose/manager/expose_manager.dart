import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../dependencies.dart';
import '../data/last_fm_credentials.dart';
import '../service/expose_service.dart';

part 'expose_manager.g.dart';

@Riverpod(keepAlive: true)
class ExposeManager extends _$ExposeManager {
  @override
  bool build() => di<ExposeService>().isLastFmAuthorized;

  bool get isLastFmAuthorized => state;

  Future<void> initListenBrains(String apiKey) =>
      di<ExposeService>().initListenBrains(apiKey);

  Future<void> authorizeLastFm(LastFmCredentials credentials) async {
    final exposeService = di<ExposeService>();
    await exposeService.authorizeLastFm(
      apiKey: credentials.apiKey,
      apiSecret: credentials.apiSecret,
    );
    state = exposeService.isLastFmAuthorized;
  }
}
