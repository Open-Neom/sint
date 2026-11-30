import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:sint/core/src/domain/models/rx_computed.dart';
import 'package:sint/core/src/domain/models/rx_frame_throttled.dart';
import 'package:sint/core/src/domain/models/rx_interface.dart';
import 'package:sint/injection/src/lifecycle.dart';
import 'package:sint/state_manager/src/domain/rx_future.dart';
import 'package:sint/state_manager/src/domain/typedefs/state_typedefs.dart';
import 'package:sint/state_manager/src/engine/list_notifier.dart';
import 'package:sint/state_manager/src/sint_listenable.dart';

/// Shared zero-Stream reactive workers and lifecycle-scoped resource helpers
/// mixed into both `SintController` and `SintService`.
///
/// Internal tracking lists are allocated lazily so controllers and services
/// that do not register workers incur zero extra heap allocations. All
/// registered workers, timers, `computed`, `frameThrottled`, `rxFuture`, and
/// `autoDispose` resources are cancelled/disposed automatically in [onClose].
mixin SintWorkersMixin on SintLifeCycleMixin {
  List<StreamSubscription<dynamic>>? _workers;
  List<Disposer>? _syncDisposers;
  List<Timer>? _timers;

  /// Whether this owner has been closed or disposed and should suppress
  /// pending worker callbacks.
  @protected
  bool get isWorkerDisposed => isClosed;

  List<StreamSubscription<dynamic>> _ensureWorkers() =>
      _workers ??= <StreamSubscription<dynamic>>[];

  List<Disposer> _ensureSyncDisposers() => _syncDisposers ??= <Disposer>[];

  List<Timer> _ensureTimers() => _timers ??= <Timer>[];

  /// Creates a memoized, glitch-free [Computed] signal scoped to this
  /// lifecycle and automatically disposes its upstream subscriptions in [onClose].
  ///
  /// Set [lazy] to `true` to defer recomputation while unobserved until read.
  Computed<T> computed<T>(T Function() compute, {bool lazy = false}) {
    final signal = Computed<T>(compute, lazy: lazy);
    _ensureSyncDisposers().add(signal.dispose);
    return signal;
  }

  /// Creates a VSync-throttled [FrameThrottledRx] view over a high-frequency
  /// [source] signal (e.g. 256 Hz EEG/sensor telemetry, DAW playheads, VR
  /// controllers, or LLM token streams) and automatically disposes it in
  /// [onClose].
  FrameThrottledRx<T> frameThrottled<T>(SintListenable<T> source) {
    final signal = FrameThrottledRx<T>(source);
    _ensureSyncDisposers().add(signal.dispose);
    return signal;
  }

  /// Creates an [RxFuture] scoped to this lifecycle (`Loading` -> `Success` /
  /// `Empty` / `Error` with stale-while-revalidate and race cancellation) and
  /// automatically disposes it in [onClose].
  RxFuture<T> rxFuture<T>(
    Future<T> Function() loader, {
    bool immediate = true,
    bool Function(T data)? isEmpty,
  }) {
    final resource = RxFuture<T>(
      loader,
      immediate: immediate,
      isEmpty: isEmpty,
    );
    _ensureSyncDisposers().add(resource.close);
    return resource;
  }

  /// Registers [resource] (`RxInterface`, [ListNotifier], [Computed],
  /// [StreamSubscription], [Timer], or [Disposer] callback) to be
  /// automatically closed/disposed when [onClose] runs.
  D autoDispose<D>(D resource) {
    if (resource is RxInterface) {
      _ensureSyncDisposers().add(resource.close);
    } else if (resource is ListNotifier) {
      _ensureSyncDisposers().add(resource.dispose);
    } else if (resource is StreamSubscription) {
      _ensureWorkers().add(resource);
    } else if (resource is Timer) {
      _ensureTimers().add(resource);
    } else if (resource is Disposer) {
      _ensureSyncDisposers().add(resource);
    } else {
      throw ArgumentError.value(
        resource,
        'resource',
        'Expected RxInterface, ListNotifier, StreamSubscription, Timer, or Disposer.',
      );
    }
    return resource;
  }

  /// Synchronous, zero-Stream worker that invokes [callback] immediately
  /// whenever [listenable] notifies (including coalesced `Sint.batch` flushes).
  /// Automatically disposes when [onClose] runs.
  Disposer everSync<T>(
    SintListenable<T> listenable,
    void Function(T) callback,
  ) {
    final disposer = listenable.addListener(() {
      if (!isWorkerDisposed && !listenable.isDisposed) {
        callback(listenable.peek);
      }
    });
    _ensureSyncDisposers().add(disposer);
    return () {
      disposer();
      _syncDisposers?.remove(disposer);
    };
  }

  /// Calls [callback] every time [rx] changes.
  ///
  /// Uses SINT's synchronous, zero-Stream [ListNotifier] engine when [rx] is a
  /// [SintListenable] (`Rx`, `Computed`), avoiding `StreamController.broadcast`
  /// allocations and coalescing cleanly inside `Sint.batch`.
  /// Auto-cancels on disposal.
  ///
  /// ```dart
  /// ever(name, (val) => print('Name changed: $val'));
  /// ```
  void ever<T>(RxInterface<T> rx, void Function(T) callback) {
    if (rx is SintListenable<T>) {
      everSync<T>(rx, callback);
      return;
    }
    _ensureWorkers().add(rx.listen(callback));
  }

  /// Calls [callback] whenever any reactive value in [listeners] changes.
  ///
  /// Uses SINT's synchronous, zero-Stream [ListNotifier] engine for every
  /// [SintListenable] (`Rx`, `Computed`) in [listeners] and automatically
  /// cleans up all subscriptions when [onClose] runs.
  ///
  /// ```dart
  /// everAll([firstName, lastName], (_) {
  ///   fullName.value = '${firstName.peek} ${lastName.peek}';
  /// });
  /// ```
  Disposer everAll(
    List<RxInterface<dynamic>> listeners,
    void Function(dynamic) callback,
  ) {
    final localDisposers = <Disposer>[];
    final localSubs = <StreamSubscription<dynamic>>[];
    for (final rx in listeners) {
      if (rx is SintListenable) {
        final disposer = rx.addListener(() {
          if (!isWorkerDisposed && !rx.isDisposed) {
            callback(rx.peek);
          }
        });
        _ensureSyncDisposers().add(disposer);
        localDisposers.add(disposer);
      } else {
        final sub = rx.listen((val) {
          if (!isWorkerDisposed) {
            callback(val);
          }
        });
        _ensureWorkers().add(sub);
        localSubs.add(sub);
      }
    }
    return () {
      for (final disposer in localDisposers) {
        disposer();
        _syncDisposers?.remove(disposer);
      }
      for (final sub in localSubs) {
        sub.cancel();
        _workers?.remove(sub);
      }
    };
  }

  /// Calls [callback] only the **first** time [rx] changes, then cancels.
  ///
  /// ```dart
  /// once(isLoggedIn, (val) => analytics.trackFirstLogin());
  /// ```
  void once<T>(RxInterface<T> rx, void Function(T) callback) {
    if (rx is SintListenable<T>) {
      late Disposer disposer;
      disposer = rx.addListener(() {
        if (isWorkerDisposed || rx.isDisposed) return;
        disposer();
        _syncDisposers?.remove(disposer);
        callback(rx.peek);
      });
      _ensureSyncDisposers().add(disposer);
      return;
    }
    late StreamSubscription<T> sub;
    sub = rx.listen((val) {
      callback(val);
      sub.cancel();
      _workers?.remove(sub);
    });
    _ensureWorkers().add(sub);
  }

  /// Calls [callback] after [rx] stops changing for [duration].
  /// Useful for search-as-you-type, form validation, etc.
  ///
  /// ```dart
  /// debounce(searchQuery, (q) => fetchResults(q),
  ///   duration: const Duration(milliseconds: 500));
  /// ```
  void debounce<T>(
    RxInterface<T> rx,
    void Function(T) callback, {
    Duration duration = const Duration(milliseconds: 400),
  }) {
    Timer? timer;
    void schedule(T val) {
      if (timer != null) {
        _timers?.remove(timer);
        timer!.cancel();
      }
      late Timer nextTimer;
      nextTimer = Timer(duration, () {
        _timers?.remove(nextTimer);
        if (!isWorkerDisposed) {
          callback(val);
        }
      });
      timer = nextTimer;
      _ensureTimers().add(nextTimer);
    }

    if (rx is SintListenable<T>) {
      final disposer = rx.addListener(() {
        if (!isWorkerDisposed && !rx.isDisposed) {
          schedule(rx.peek);
        }
      });
      _ensureSyncDisposers().add(disposer);
      return;
    }

    _ensureWorkers().add(rx.listen(schedule));
  }

  /// Calls [callback] at most once per [duration], ignoring
  /// intermediate changes. Useful for rate-limiting updates.
  ///
  /// ```dart
  /// interval(scrollPosition, (pos) => loadMore(pos),
  ///   duration: const Duration(seconds: 1));
  /// ```
  void interval<T>(
    RxInterface<T> rx,
    void Function(T) callback, {
    Duration duration = const Duration(seconds: 1),
  }) {
    var canCall = true;
    void handle(T val) {
      if (!canCall || isWorkerDisposed) return;
      canCall = false;
      callback(val);
      late Timer timer;
      timer = Timer(duration, () {
        _timers?.remove(timer);
        canCall = true;
      });
      _ensureTimers().add(timer);
    }

    if (rx is SintListenable<T>) {
      final disposer = rx.addListener(() {
        if (!isWorkerDisposed && !rx.isDisposed) {
          handle(rx.peek);
        }
      });
      _ensureSyncDisposers().add(disposer);
      return;
    }

    _ensureWorkers().add(rx.listen(handle));
  }

  @override
  void onClose() {
    final timers = _timers;
    if (timers != null && timers.isNotEmpty) {
      for (final timer in timers) {
        timer.cancel();
      }
      timers.clear();
    }
    final workers = _workers;
    if (workers != null && workers.isNotEmpty) {
      for (final sub in workers) {
        sub.cancel();
      }
      workers.clear();
    }
    final syncDisposers = _syncDisposers;
    if (syncDisposers != null && syncDisposers.isNotEmpty) {
      final snapshot = List<Disposer>.of(syncDisposers);
      syncDisposers.clear();
      for (final disposer in snapshot) {
        disposer();
      }
    }
    super.onClose();
  }
}
