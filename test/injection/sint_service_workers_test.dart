import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sint/sint.dart';

class _SessionSyncService extends SintService {
  final token = ''.obs;
  final region = 'us'.obs;
  final rawTick = 0.obs;
  final query = ''.obs;
  final scrollPos = 0.obs;

  late final summary = computed(() => '${region.value}:${token.value}');
  late final uiTick = frameThrottled(rawTick);

  final everLog = <String>[];
  final everSyncLog = <String>[];
  final everAllLog = <String>[];
  final onceLog = <String>[];
  final debounceLog = <String>[];
  final intervalLog = <int>[];
  var customResourceDisposed = false;

  @override
  void onInit() {
    super.onInit();
    // Touch lazy computed so its dependency subscriptions exist before workers.
    summary.value;
    ever<String>(token, everLog.add);
    everSync<String>(token, everSyncLog.add);
    everAll([token, region], (_) => everAllLog.add(summary.value));
    once<String>(token, onceLog.add);
    autoDispose(() => customResourceDisposed = true);
    debounce<String>(
      query,
      debounceLog.add,
      duration: const Duration(milliseconds: 200),
    );
    interval<int>(
      scrollPos,
      intervalLog.add,
      duration: const Duration(milliseconds: 300),
    );
  }
}

void main() {
  setUp(Sint.reset);
  tearDown(Sint.reset);

  group('Issue #16 — SintService reactive workers & auto-disposal', () {
    test('ever, everAll, once, computed, and frameThrottled fire on SintService and auto-dispose on force delete', () {
      final service = Sint.put(_SessionSyncService());

      service.token.value = 'abc';
      service.region.value = 'eu';
      service.token.value = 'xyz';

      expect(service.everLog, ['abc', 'xyz']);
      expect(service.everSyncLog, ['abc', 'xyz']);
      expect(service.everAllLog, ['us:abc', 'eu:abc', 'eu:xyz']);
      expect(service.onceLog, ['abc']);
      expect(service.summary.value, 'eu:xyz');
      expect(service.uiTick.isDisposed, isFalse);
      expect(service.customResourceDisposed, isFalse);

      // Permanent SintService survives non-forced delete, then disposes on force: true.
      expect(Sint.delete<_SessionSyncService>(), isFalse);
      expect(service.isClosed, isFalse);

      expect(Sint.delete<_SessionSyncService>(force: true), isTrue);
      expect(service.isClosed, isTrue);
      expect(service.uiTick.isDisposed, isTrue);
      expect(service.customResourceDisposed, isTrue);

      // Mutations after onClose must not trigger any worker callbacks.
      service.token.value = 'after-close';
      service.region.value = 'jp';
      expect(service.everLog, ['abc', 'xyz']);
      expect(service.everSyncLog, ['abc', 'xyz']);
      expect(service.everAllLog, ['us:abc', 'eu:abc', 'eu:xyz']);
    });

    test('debounce and interval on SintService respect durations and cancel pending timers on onClose', () {
      fakeAsync((async) {
        final service = Sint.put(_SessionSyncService());

        service.query.value = 's';
        async.elapse(const Duration(milliseconds: 100));
        service.query.value = 'si';
        async.elapse(const Duration(milliseconds: 100));
        service.query.value = 'sint';
        expect(service.debounceLog, isEmpty);

        async.elapse(const Duration(milliseconds: 200));
        expect(service.debounceLog, ['sint']);

        service.scrollPos.value = 10;
        service.scrollPos.value = 20;
        expect(service.intervalLog, [10]);
        async.elapse(const Duration(milliseconds: 300));
        service.scrollPos.value = 30;
        expect(service.intervalLog, [10, 30]);

        // Schedule a debounce timer then tear down the service before it fires.
        service.query.value = 'leaked?';
        Sint.delete<_SessionSyncService>(force: true);
        async.elapse(const Duration(seconds: 1));
        expect(service.debounceLog, ['sint']);
      });
    });
  });
}
