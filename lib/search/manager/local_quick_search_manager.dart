import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../dependencies.dart';
import '../../local_audio/data/local_search_result.dart';
import '../../local_audio/service/local_audio_service.dart';

part 'local_quick_search_manager.g.dart';

@riverpod
class LocalQuickSearchManager extends _$LocalQuickSearchManager {
  late final LocalAudioService _localAudioService = di<LocalAudioService>();

  @override
  Future<LocalSearchResult?> build(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return null;
    return _localAudioService.search(trimmed);
  }
}
