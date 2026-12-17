import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';

/// What happens to a call while another action of the same [ActionGate] runs.
enum ActionMode {
  /// The new call is skipped (send, book, create, refresh).
  drop,

  /// The new call waits for its turn (change and save).
  queue,

  /// The latest call wins (search). It runs in parallel to older `restart`
  /// calls and discards their results, but waits for `drop` and `queue` calls.
  /// Older calls are NOT cancelled, so only use this for reads.
  restart,
}

sealed class ActionResult<T> {
  const ActionResult();

  T? get valueOrNull => switch (this) {
    ActionCompleted(:final value) => value,
    _ => null,
  };
}

final class ActionCompleted<T> extends ActionResult<T> {
  const ActionCompleted(this.value);
  final T value;
}

final class ActionFailed<T> extends ActionResult<T> {
  const ActionFailed(this.error, this.stackTrace);
  final Object error;
  final StackTrace stackTrace;
}

/// The action did not run, or a newer `restart` call replaced its result.
final class ActionSkipped<T> extends ActionResult<T> {
  const ActionSkipped();
}

/// Coordinates async actions. Only `restart` actions may overlap each other.
///
/// Keep it in a field, one gate per resource. Never `await` a `queue` or
/// `restart` call inside another action of the same gate, that can deadlock.
final class ActionGate {
  int _pending = 0;
  int _generation = 0;
  Future<void>? _all;
  Future<void>? _exclusive;

  /// Whether an action is running or waiting.
  bool get isBusy => _pending > 0;

  /// [beforeStart] runs after waiting for previous actions. If it returns a
  /// future, [action] starts after it, but not if a newer `restart` call came in
  /// meanwhile. Without a future [action] starts synchronously.
  ///
  /// [onResult] is called before the next action starts, but not for skipped
  /// actions. Errors of [beforeStart] and [action] are returned as
  /// [ActionFailed], not thrown.
  Future<ActionResult<T>> run<T>(
    Future<T> Function() action, {
    required ActionMode mode,
    Future<void>? Function()? beforeStart,
    void Function(ActionResult<T> result)? onResult,
  }) async {
    if (mode == ActionMode.drop && isBusy) return ActionSkipped<T>();

    final isRestart = mode == ActionMode.restart;
    final generation = isRestart ? ++_generation : null;
    bool isOutdated() => generation != null && generation != _generation;

    // `restart` only waits for drop/queue actions, all others wait for all.
    final previous = isRestart ? _exclusive : _all;
    final done = Completer<void>();
    final all = _all;
    if (isRestart && all != null) {
      _all = Future.wait([all, done.future]);
    } else {
      _all = done.future;
    }
    if (!isRestart) _exclusive = done.future;
    _pending++;

    try {
      // Without this check the action would start a microtask too late.
      if (previous != null) await previous;
      if (isOutdated()) return ActionSkipped<T>();

      ActionResult<T> result;
      try {
        final ready = beforeStart?.call();
        if (ready != null) {
          await ready;
          if (isOutdated()) return ActionSkipped<T>();
        }
        result = ActionCompleted(await action());
      } catch (error, stackTrace) {
        result = ActionFailed(error, stackTrace);
      }
      if (isOutdated()) return ActionSkipped<T>();

      onResult?.call(result);
      return result;
    } finally {
      if (--_pending == 0) _all = _exclusive = null;
      done.complete();
    }
  }
}

/// Runs actions of an async notifier through an [ActionGate] and writes
/// loading, data and error to [state].
///
/// Disable the automatic retry of the provider or keep it short. Actions wait
/// for `build()`, and with the default retry a `build()` that keeps throwing
/// exceptions only finishes after more than 38 seconds:
///
/// ```dart
/// Duration? noRetry(int retryCount, Object error) => null;
///
/// @Riverpod(retry: noRetry)
/// ```
///
/// `retry: null` is not enough, it falls back to the default.
mixin AsyncActions<T> on AnyNotifier<AsyncValue<T>, T> {
  final _gate = ActionGate();
  int _running = 0;

  /// Implemented by every async and stream notifier.
  Future<T> get future;

  /// [action] returns the new state. It starts after `build()` has finished,
  /// otherwise `build()` would overwrite its result. A rebuild during the
  /// action is not prevented, then the last one to finish wins.
  ///
  /// With [dropWhileBuilding] a [ActionMode.drop] call is skipped instead of
  /// waiting for `build()`, e.g. for a refresh. It has no effect on other modes.
  ///
  /// [initialProgress] is the progress of the loading state, from 0 to 1.
  ///
  /// Never `await` [future] inside [action], it only completes after the action.
  ///
  /// If the notifier is disposed before the start, the action doesn't run and
  /// the result is [ActionFailed] with a [NotifierDisposedException]. If it is
  /// disposed later, the result is returned but not written to the state.
  Future<ActionResult<T>> runAction(
    Future<T> Function() action, {
    required ActionMode mode,
    bool dropWhileBuilding = false,
    num? initialProgress,
  }) {
    if (mode == ActionMode.drop &&
        dropWhileBuilding &&
        ref.mounted &&
        _running == 0 &&
        state.isLoading) {
      return Future.value(ActionSkipped<T>());
    }

    return _gate.run(
      () async {
        if (!ref.mounted) throw const NotifierDisposedException();

        _running++;
        try {
          state = initialProgress != null
              ? AsyncLoading<T>(progress: initialProgress)
              : AsyncLoading<T>();
          return await action();
        } finally {
          _running--;
        }
      },
      mode: mode,
      beforeStart: () {
        final isBuilding = ref.mounted && _running == 0 && state.isLoading;
        return isBuilding ? _buildFinished() : null;
      },
      onResult: (result) {
        if (!ref.mounted) return;
        switch (result) {
          case ActionCompleted(:final value):
            state = AsyncData(value);
          case ActionFailed(:final error, :final stackTrace):
            state = AsyncError(error, stackTrace);
          case ActionSkipped():
            break;
        }
      },
    );
  }

  Future<void> _buildFinished() async {
    try {
      await future;
    } catch (_) {
      // A failed build is already in the state, the action may still run.
    }
  }
}

/// The notifier was disposed before the action could start.
final class NotifierDisposedException implements Exception {
  const NotifierDisposedException();
}
