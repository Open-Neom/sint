import 'package:sint/injection/src/lifecycle.dart';
import 'package:sint/state_manager/src/engine/sint_workers_mixin.dart';

import 'list_notifier.dart';

/// A base controller class that provides state management functionality.
///
/// Extend this class to create a controller that can be used with SINT's
/// state management system. This class provides methods to update the UI
/// when the controller's state changes.
///
/// Includes reactive **workers** (`ever`, `everAll`, `everSync`, `once`,
/// `debounce`, `interval`), scoped **`computed`**, **`frameThrottled`**,
/// **`rxFuture`**, and **`autoDispose`** helpers via [SintWorkersMixin] that
/// automatically clean up when the controller is disposed.
///
/// Example:
/// ```dart
/// class CounterController extends SintController {
///   final count = 0.obs;
///   late final doubled = computed(() => count.value * 2);
///
///   @override
///   void onInit() {
///     super.onInit();
///     ever(count, (val) => print('Count changed synchronously to $val'));
///     debounce(count, (val) => saveToDb(val));
///   }
///
///   void increment() => count.value++;
/// }
/// ```
abstract class SintController extends ListNotifier
    with SintLifeCycleMixin, SintWorkersMixin {
  @override
  bool get isWorkerDisposed => isClosed || isDisposed;

  /// Notifies listeners to update the UI.
  ///
  /// When called without parameters, it will update all ui that depend on
  /// this controller. You can also specify specific widget IDs to update only
  /// those ui.
  ///
  /// Parameters:
  /// - [ids]: Optional list of widget IDs to update. If null, updates all ui.
  /// - [condition]: If false, the update will be skipped.
  ///
  void update([List<Object>? ids, bool condition = true]) {
    if (!condition) {
      return;
    }
    if (ids == null) {
      refresh();
    } else {
      for (final id in ids) {
        refreshGroup(id);
      }
    }
  }
}
