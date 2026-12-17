import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:musicpod/common/util/action_gate.dart';

class _TestAsyncNotifier extends AsyncNotifier<int> with AsyncActions<int> {
  Completer<int>? buildCompleter;

  @override
  Future<int> build() => buildCompleter?.future ?? Future.value(0);

  Future<ActionResult<int>> execute(
    Future<int> Function() action, {
    required ActionMode mode,
    bool dropWhileBuilding = false,
  }) => runAction(action, mode: mode, dropWhileBuilding: dropWhileBuilding);
}

final _testProvider =
    AsyncNotifierProvider.autoDispose<_TestAsyncNotifier, int>(
      _TestAsyncNotifier.new,
    );

void main() {
  group('AsyncActions & ActionGate', () {
    test('drop skips concurrent calls while busy', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final sub = container.listen(_testProvider, (_, __) {});
      addTearDown(sub.close);
      await container.read(_testProvider.future);

      final first = Completer<int>();
      var calls = 0;

      final f1 = container.read(_testProvider.notifier).execute(() {
        calls++;
        return first.future;
      }, mode: ActionMode.drop);

      final f2 = container.read(_testProvider.notifier).execute(() async {
        calls++;
        return 99;
      }, mode: ActionMode.drop);

      expect(await f2, isA<ActionSkipped<int>>());
      expect(calls, 1);

      first.complete(42);
      final r1 = await f1;
      expect(r1, isA<ActionCompleted<int>>());
      expect(r1.valueOrNull, 42);
      expect(container.read(_testProvider).value, 42);
    });

    test(
      'dropWhileBuilding skips drop action while build() is loading',
      () async {
        final buildCompleter = Completer<int>();
        final container = ProviderContainer(
          overrides: [
            _testProvider.overrideWith(
              () => _TestAsyncNotifier()..buildCompleter = buildCompleter,
            ),
          ],
        );
        addTearDown(container.dispose);

        final sub = container.listen(_testProvider, (_, __) {});
        addTearDown(sub.close);

        final res = await container
            .read(_testProvider.notifier)
            .execute(
              () async => 10,
              mode: ActionMode.drop,
              dropWhileBuilding: true,
            );

        expect(res, isA<ActionSkipped<int>>());

        buildCompleter.complete(5);
        await container.read(_testProvider.future);
        expect(container.read(_testProvider).value, 5);
      },
    );

    test(
      'queue executes concurrent calls sequentially without dropping',
      () async {
        final container = ProviderContainer();
        addTearDown(container.dispose);

        final sub = container.listen(_testProvider, (_, __) {});
        addTearDown(sub.close);
        await container.read(_testProvider.future);

        final first = Completer<int>();
        final order = <String>[];

        final f1 = container.read(_testProvider.notifier).execute(() async {
          order.add('start-1');
          final value = await first.future;
          order.add('end-1');
          return value;
        }, mode: ActionMode.queue);

        final f2 = container.read(_testProvider.notifier).execute(() async {
          order.add('start-2');
          order.add('end-2');
          return 2;
        }, mode: ActionMode.queue);

        await Future<void>.delayed(Duration.zero);
        expect(order, ['start-1']);

        first.complete(1);
        expect((await f1).valueOrNull, 1);
        expect((await f2).valueOrNull, 2);
        expect(order, ['start-1', 'end-1', 'start-2', 'end-2']);
        expect(container.read(_testProvider).value, 2);
      },
    );

    test(
      'restart ignores stale completions when a newer call starts',
      () async {
        final container = ProviderContainer();
        addTearDown(container.dispose);

        final sub = container.listen(_testProvider, (_, __) {});
        addTearDown(sub.close);
        await container.read(_testProvider.future);

        final first = Completer<int>();
        final second = Completer<int>();

        final f1 = container
            .read(_testProvider.notifier)
            .execute(() => first.future, mode: ActionMode.restart);
        final f2 = container
            .read(_testProvider.notifier)
            .execute(() => second.future, mode: ActionMode.restart);

        second.complete(2);
        expect((await f2).valueOrNull, 2);
        expect(container.read(_testProvider).value, 2);

        first.complete(1);
        expect(await f1, isA<ActionSkipped<int>>());
        expect(container.read(_testProvider).value, 2);
      },
    );

    test(
      'restart waits for build() and skips superseded calls before start',
      () async {
        final buildCompleter = Completer<int>();
        final container = ProviderContainer(
          overrides: [
            _testProvider.overrideWith(
              () => _TestAsyncNotifier()..buildCompleter = buildCompleter,
            ),
          ],
        );
        addTearDown(container.dispose);

        final sub = container.listen(_testProvider, (_, __) {});
        addTearDown(sub.close);

        var firstRan = false;
        final f1 = container.read(_testProvider.notifier).execute(() async {
          firstRan = true;
          return 1;
        }, mode: ActionMode.restart);
        final f2 = container
            .read(_testProvider.notifier)
            .execute(() async => 2, mode: ActionMode.restart);

        buildCompleter.complete(0);

        expect(await f1, isA<ActionSkipped<int>>());
        expect(firstRan, isFalse);
        expect((await f2).valueOrNull, 2);
        expect(container.read(_testProvider).value, 2);
      },
    );

    test(
      'does not throw when autoDispose provider is disposed mid-flight',
      () async {
        final container = ProviderContainer();
        addTearDown(container.dispose);

        final sub = container.listen(_testProvider, (_, __) {});
        await container.read(_testProvider.future);

        final completer = Completer<int>();
        final future = container
            .read(_testProvider.notifier)
            .execute(() => completer.future, mode: ActionMode.drop);

        sub.close();
        await Future<void>.delayed(Duration.zero);

        completer.complete(7);
        final result = await future;
        expect(result, isA<ActionCompleted<int>>());
        expect(result.valueOrNull, 7);
      },
    );
  });
}
