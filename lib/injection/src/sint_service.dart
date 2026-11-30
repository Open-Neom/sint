import 'package:sint/injection/src/lifecycle.dart';
import 'package:sint/state_manager/src/engine/sint_workers_mixin.dart';

/// Base class for long-lived, application-wide services in Pillar I (Injection).
///
/// Unlike `SintController` (whose lifecycle is tied to routes unless marked
/// `permanent: true` or `fenix: true`), a [SintService] defaults to
/// **`permanent: true`** when registered via `Sint.put`, `Sint.putAsync`, or
/// `Sint.lazyPut`, surviving route pops and `Sint.deleteAll(force: false)`
/// until `Sint.delete<MyService>(force: true)` or `Sint.reset()` is called.
///
/// Includes zero-Stream reactive workers (`ever`, `everAll`, `everSync`,
/// `once`, `debounce`, `interval`), `computed`, `frameThrottled`, `rxFuture`,
/// and `autoDispose` via [SintWorkersMixin] with automatic teardown in
/// [onClose].
///
/// ```dart
/// class AuthService extends SintService {
///   final token = RxnString();
///
///   @override
///   void onInit() {
///     super.onInit();
///     ever(token, (next) => syncAuthHeader(next));
///   }
/// }
/// ```
abstract class SintService with SintLifeCycleMixin, SintWorkersMixin {}
