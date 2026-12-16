import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'search_trigger_manager.g.dart';

@immutable
class SearchTriggerState {
  const SearchTriggerState({this.nonce = 0, this.initialQuery});

  final int nonce;
  final String? initialQuery;
}

@Riverpod(keepAlive: true)
class SearchTriggerManager extends _$SearchTriggerManager {
  @override
  SearchTriggerState build() => const SearchTriggerState();

  void open({String? initialQuery}) {
    state = SearchTriggerState(
      nonce: state.nonce + 1,
      initialQuery: initialQuery,
    );
  }
}
