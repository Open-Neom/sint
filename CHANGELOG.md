# Changelog - sint

## [2.4.0] - 2026-11-30

### Pillar N — iOS Edge-Only Back Gesture Default & Global `SintApp.customTransition` Fix ([#20](https://github.com/Open-Neom/sint/issues/20))
- **Edge-Only iOS Interactive Back Swipe by Default (`limitedSwipe: true`)**: Fixed `SintPageRouteTransitionMixin.buildPageTransitions` so iOS interactive back gestures default to the leading screen edge (`limitedSwipe: true`, matching native Cupertino/iOS and GetX 4.x) instead of intercepting mid-screen horizontal drags inside `PageView`, `TabBarView`, and cards. Full-screen back swipe remains available as an explicit opt-in via `SintApp(limitedSwipe: false)` globally or `SintPage(limitedSwipe: false)` / `SintRoute.page(limitedSwipe: false)` per route, while `gestureWidth` constrains the leading-edge hit zone directly.
- **Global `SintApp.customTransition` Precedence Fix**: Fixed `SintRoot` and `SintPageRouteTransitionMixin` so setting `SintApp(customTransition: ...)` without an explicit `defaultTransition` actually runs the global custom transition instead of being shadowed by the default theme transition.
- **Granular `MediaQuery.paddingOf` in `SintBackGestureDetector`**: Switched `_dragAreaWidth` from `context.mediaQuery.padding` to `MediaQuery.paddingOf(context)`, avoiding unnecessary rebuilds on keyboard/orientation changes.

### Pillar I & S — Zero-Stream Reactive Workers on `SintService` ([#16](https://github.com/Open-Neom/sint/issues/16))
- **Shared `SintWorkersMixin` Across `SintController` & `SintService`**: Extracted SINT's zero-Stream synchronous worker engine into `SintWorkersMixin on SintLifeCycleMixin` (lazy nullable worker/timer lists with zero heap overhead when unused) and mixed it into both `SintController` and `SintService` (also exported from headless `package:sint/rx.dart`). Services extending `SintService` now natively support `ever`, `everAll`, `everSync`, `once`, `debounce`, `interval`, `computed`, `frameThrottled`, `rxFuture`, and `autoDispose` inside `onInit()`, with automatic cleanup and timer cancellation on `onClose()`.

### Developer Experience — Expanded `sint:migrate` & `sint:audit` CLI Rules ([#15](https://github.com/Open-Neom/sint/issues/15))
- **Real-World GetX Pattern Rewrites**: `dart run sint:migrate` now rewrites `SnackPosition.BOTTOM` → `SnackPosition.bottom`, `SnackPosition.TOP` → `SnackPosition.top`, `GetSingleTickerProviderStateMixin` → `SingleTickerProviderStateMixin`, and `GetTickerProviderStateMixin` → `TickerProviderStateMixin` safely outside comments and string literals, and updates `pubspec.yaml` dependencies to `sint: ^2.4.0`.
- **Two New Audit Rules (12 Total)**:
  - `sint_no_get_platform` (`WARN`): Flags legacy `GetPlatform.*` calls with replacement guidance (`kIsWeb` / `defaultTargetPlatform` from `package:flutter/foundation.dart`).
  - `pubspec_intl_version` (`WARN`): Preflight check on `pubspec.yaml` warning when `intl` is pinned below `0.20` (`material_ui ^1.11.1` requires `intl: ^0.20.2`), with `# sint-ignore: pubspec_intl_version` support.

### Benchmarks — Reproducible Native AOT Competitor Matrix ([#18](https://github.com/Open-Neom/sint/issues/18))
- **Native AOT Competitor Suite (`tool/aot_benchmark.dart` & `test/benchmarks/BASELINE_2.4.0_AOT.md`)**: Added a zero-dependency `dart compile exe` native AOT runner outputting hardware/SDK metadata, JSON, and Markdown tables comparing SINT against `ValueNotifier`, Riverpod (`ProviderContainer` + `select`), and BLoC / `Cubit` across standard CRUD transactions (**12.56×** vs unbatched `ValueNotifier`), 256 Hz telemetry bursts (**7.57×** with `FrameThrottledRx`, **7.07×** with `Sint.frameBatch`), 240 tok/s on-device LLM streaming (**3.68×** vs `ValueNotifier`, **4.76×** vs BLoC), and 10,000-node RSS / per-1,000-update allocation footprints.
- **Extended Live Flutter-Test Suite**: Added the 240 tok/s LLM streaming benchmark to `test/benchmarks/high_frequency_benchmark_test.dart` (**3.04×** faster than `ValueNotifier`, **7.61×** faster than immutable broadcast `Stream`).

### Documentation — Large GetX Migration Guide & Brazilian Portuguese (`pt_BR`) Parity ([#17](https://github.com/Open-Neom/sint/issues/17), [#19](https://github.com/Open-Neom/sint/pull/19), [#14](https://github.com/Open-Neom/sint/issues/14))
- **Large GetX Codebase Migration Guide**: Merged community PR [#19](https://github.com/Open-Neom/sint/pull/19) (`docs/MIGRATING_LARGE_GETX_APPS.md`) covering phased rollouts, `GetConnect`, `GetStorage`, `GetPlatform`, `SnackPosition`, `TickerProvider`, and `intl` upgrades for production codebases.
- **Brazilian Portuguese (`pt_BR`) Documentation Overhaul**: Elevated all five files in `documentation/pt_BR/` (`README.md`, `state_management.md`, `injection_management.md`, `navigation_management.md`, `translation_management.md`) to full SINT `2.4.0` parity with zero stale legacy GetX snippets.
- 100% backwards-compatible minor release (`2.4.0`): all `@Deprecated` `Get*` aliases and `SintMaterialApp` / `SintCupertinoApp` bridges remain intact throughout `2.x`.

## [2.3.0] - 2026-11-22

### Pillar S — High-Frequency Real-Time UI Primitives (`Sint.frameBatch`, `FrameThrottledRx`, `ObxSelect`)
- **VSync-Aligned Frame Coalescing (`Sint.frameBatch` & `Sint.flushFrameBatch`)**: Added `ListNotifier.frameBatch` / `Sint.frameBatch` and `Sint.flushFrameBatch()` to coalesce rapid multi-tick reactive mutations (256 Hz EEG biosignals, DAW playheads/meters, VR controller telemetry, 50–100+ tok/s LLM streams) into **at most one UI flush right before the next display VSync** with zero per-tick allocations — delivering **8× fewer UI dispatches** and **3.56× faster** throughput than unbatched `ValueNotifier` in the 60-frame telemetry benchmark (`test/benchmarks/high_frequency_benchmark_test.dart`). Uses `SchedulerBinding.instance.scheduleFrameCallback` in Flutter apps and deterministic microtask/custom `ListNotifier.frameScheduler` support in headless unit tests.
- **Zero-Stream Frame-Throttled Signal (`FrameThrottledRx<T>`)**: Added `FrameThrottledRx<T>` (`rx.throttledToFrame()`, `Sint.frameThrottled(rx)`, and `SintController.frameThrottled(rx)` with automatic `onClose()` disposal, also exported from headless `package:sint/rx.dart`). Coalesces high-frequency upstream bursts to at most 1 notification per VSync frame, skips scheduling when unobserved (`listenersLength == 0`), suppresses sub-frame oscillations returning to the last emitted value (`0 -> 1 -> 0` emits 0 notifications), and flushes in the same frame when combined with `Sint.frameBatch`.
- **Inline Fine-Grained Selector Widget (`ObxSelect<T>`)**: Added `ObxSelect<T>(selector: ..., builder: ..., equals: ..., debugLabel: ...)` so widgets can subscribe to a single projected slice of a complex `Rx<Model>` or `RxMap` with optional custom equality (`equals:`), `SintScope` isolation, and zero boilerplate `Computed` fields.

### Developer Experience — Automated Migration & 10-Rule Architectural Linter (`dart run sint:migrate` & `dart run sint:audit`)
- **Zero-Dependency Pure-Dart CLIs (`bin/migrate.dart` & `bin/audit.dart`)**:
  - `dart run sint:migrate [dir] [--dry-run | --apply | --strict | --fail-on-warnings | --rule= | --json]` safely previews or applies GetX → SINT migrations (`pubspec.yaml` dependency replacement with deduplication, `package:get/*` → `package:sint/sint.dart`, and `Get*` → `Sint*` / `getPages:` → `sintPages:` rewrites outside comments and string literals).
  - `dart run sint:audit [dir] [--strict] [--fail-on-warnings] [--rule=a,b] [--json]` provides a read-only CI architectural linter covering **10 rules empirically validated across 7,500+ Open Neom Dart files**: `sint_no_get_connect`, `bind_put_closure_trap`, `sint_back_inside_modal`, `avoid_sint_put_in_build`, `avoid_direct_navigator`, `prefer_sint_find_or_null`, `prefer_sint_find_or_put`, `prefer_contract_binding`, `prefer_sint_batch`, and `--strict` `deprecated_flutter_ui_import`, with per-rule summary counts and `// sint-ignore: <code>` inline suppressions.

### Pillar I & N — Ecosystem Ergonomics & Headless Safety (`Sint.findOrPut`, `Sint.argumentsAs<T>()`)
- **Atomic `Sint.findOrPut<S>(builder, {tag, permanent})`**: Single `O(1)` find-or-register helper honoring active `SintScope` overrides without eagerly instantiating `builder` when `S` is already registered — replacing `Sint.isRegistered<T>() ? Sint.find<T>() : Sint.put(T())` boilerplate across modular apps.
- **Type-Safe `Sint.argumentsAs<T>()` & Headless-Safe Route Getters**: Added `T? Sint.argumentsAs<T>()` (never throws `TypeError` on null or mismatched route arguments) and guarded `arguments`, `args<T>()`, `parameters`, `pathParams`, `queryParams`, `routeParam`, `pathParam`, `queryParam`, and `queryParamOrDefault` when `!SintRoot.treeInitialized`, eliminating `try/catch` wrappers in controllers during headless unit tests.
- **Strict Package Lint Hardening (`analysis_options.yaml`)**: Enabled `only_throw_errors`, `cancel_subscriptions`, `close_sinks`, `literal_only_boolean_expressions`, `no_adjacent_strings_in_list`, `throw_in_finally`, `prefer_final_in_for_each`, `unnecessary_null_checks`, and `use_super_parameters` across `sint`, converting the last raw-`String` throw in `Sint.find<S>()` to a typed `StateError`.

### Observability — Built-in Runtime Diagnostics, `onRebuild` Hook & VM Service Extensions (`Sint.diagnostics`)
- **Unified 4-Pillar Runtime Inspector (`Sint.diagnostics`)**: Added `SintDiagnostics` (`Sint.diagnostics.snapshot()`, `stateSnapshot()`, `dependenciesSnapshot()`, `routesSnapshot()`, `localizationSnapshot()`), opt-in `Obx` / `ObxSelect` rebuild hot-spot tracking (`Sint.diagnostics.enableRebuildTracking = true`, optional `debugLabel:` on `Obx` and `ObxSelect`, and descending-sorted `rebuildStats()`), and an external `Sint.diagnostics.onRebuild` callback hook so client circuit-breakers like `sint_sentinel` can monitor runaway reactive loops with zero package coupling.
- **Automatic Dart VM Service Extensions (`ext.sint.*`)**: `SintRootState.onInit()` automatically registers `ext.sint.getSnapshot`, `ext.sint.getDependencies`, `ext.sint.getRoutes`, `ext.sint.getLocalization`, and `ext.sint.getRebuildStats` in debug and profile builds (`!kReleaseMode`) for Flutter DevTools and external inspectors.

### Documentation & Positioning
- Elevated `README.md`, `documentation/es_ES/README.md`, `ROADMAP.md`, `llms.txt`, and all 8 `en_US`/`es_ES` pillar guides to SINT `2.3.0`, showcasing real production workloads from Open Neom's extreme-performance ecosystem (audio DAW/DSP, 3D/VR + Flutter GPU, 256 Hz EEG, edge AI/LLM streaming, and 70+ module Web/Wasm suites) and removing all stale legacy GetX documentation snippets.
- 100% backwards-compatible minor release (`2.3.0`): all `@Deprecated` `Get*` aliases and `SintMaterialApp` / `SintCupertinoApp` bridges remain intact throughout `2.x`.

## [2.2.2] - 2026-11-22

### Flutter 3.50 / Dart 3.14 Clean Analysis (160/160 Pub Points Target) & SDK Decoupling
- **Removed 49 Deprecated `flutter/material.dart` & `flutter/cupertino.dart` Imports**: Decoupled Pillar I (`injection`), Pillar S (`state_manager`), the core router (`sint_delegate`, `sint_page`, `sint_page_route`, `sint_middleware`, `page_redirect`, `middleware_runner`), all 11 transition helpers, gesture widgets, and snackbar/overlay controllers to pure `package:flutter/widgets.dart`, retaining explicit `// ignore: deprecated_member_use` only on the 14 intentional `SINT 2.x` legacy SDK compatibility bridge files.
- **Standalone `example/main.dart` & Formatting**: Modernized `example/main.dart` to `SintApp` + `package:material_ui/material_ui.dart` + `SintAppBar` + `computed()` (fixing `Bind.put(CounterController())` instantiation), updated `MIGRATION_DESIGN_SYSTEMS.md` and `lib/sint.dart` notices, upgraded `material_ui: ^1.11.1`, `cupertino_ui: ^1.1.7`, `web: ^1.1.2`, and `fake_async: ^1.3.3`, and formatted all 194 Dart source files (`dart format`).

### Pillar N — Standalone `SintApp` Parity, Zero-Allocation Transitions & Leak-Free Snackbars
- **Zero-Leak `SnackbarController` & Standalone `SintSnackBar`**: Disposed `_curvedAnimation` and removed animation status listeners on `removeOverlay()`, switched optional backdrop blur/color animations to lazy `controller.drive(CurveTween(...))` (only allocated when `overlayBlur > 0`), stopped ticking an unused pulse `AnimationController` when `SintSnackBar.icon` is not an `Icon`, skipped post-frame `FutureBuilder<Size>` layout reads when `barBlur == 0 && leftBarIndicatorColor == null`, switched `MediaQuery.of(context)` to granular `MediaQuery.viewInsetsOf` / `paddingOf`, and rendered `material_ui.Material` / `LinearProgressIndicator` on standalone `SintApp`.
- **`MaterialApp` Fallback Parity for `Sint.snackbar()` & `Sint.showOverlay()`**: Guarded `SnackbarExtension`, `SnackbarController` (with a resettable fallback queue cleared by `Sint.reset()`), and `OverlayExtension` with `SintRoot.treeInitialized` + `Sint.resolveNavigator()`, so all SINT overlays work safely inside standalone `MaterialApp` widget tests.
- **Zero-Allocation `const` Transitions, `SintAppBar` Standalone Parity & `RouteData` Modal Detection**: Converted all 11 transition classes to `const` with static `Tween<Offset>`s, deduplicated `SintBackGestureDetector`, honored `material_ui.Theme.of(context).pageTransitionsTheme` and `cupertino_ui` parallax inside `SintApp(enableLegacyCompatibility: false)`, added standalone `material_ui.AppBar` / `IconButton` / `Theme` support to `SintAppBar`, and extended `RouteData.ofRoute` to classify `material_ui.DialogRoute`, `cupertino_ui.CupertinoDialogRoute`, and `cupertino_ui.CupertinoModalPopupRoute`.

### Pillar I & S — Downward Generic Type Hardening & Dynamic ID Group Pruning
- **Type-Safe `Bind.*` Inside `List<Bind>` & `dynamic` Guard**: `Bind.put`, `Bind.putContract`, `Bind.lazyPut`, `Bind.contract`, `Bind.create`, and `Bind.spawn` return `Bind<dynamic>` on their static signature so downward context from `List<Bind>` never coerces unannotated `<S>` to `dynamic`, while `_insert<S>` explicitly rejects accidental `dynamic` registrations with `ArgumentError`.
- **Automatic `ListNotifier._updatersGroupIds` Pruning**: `addListenerId` / `removeListenerId` now remove empty dynamic ID groups on unmount, preventing unbounded `HashMap` growth in long-lived `SintService` / `SintController` instances.

## [2.2.1] - 2026-11-15

### Pillar N — Full `Navigator` Compatibility Extensions (`maybePop`, `canPop`, `resolveNavigator`) & Host Fallback
- **Native `Sint.maybePop<T>([result, id])` & `Sint.canPop`**:
  - Added `Sint.maybePop<T>([T? result, String? id])` backed by `SintDelegate.popRoute(result: result)` to replace `Navigator.maybePop(context)` across pages and overlays: closes active `PopupRoute` overlays (`Dialog`, `BottomSheet`, `PopupMenu`) with `result` first, honors `PopScope(canPop: false)` dispositions, pops SINT route history cleanly, and safely returns `false` on root routes without throwing or blanking Web deep-links.
  - Added `Sint.canPop` (`canBack || isOverlaid || resolveNavigator()?.canPop()`) for context-free back/close UI branching without `Navigator.of(context).canPop()`.
  - Hardened `Sint.pop<T>([T? result, String? id])` and `Sint.closeOverlay()` with `canPop()` guards so repeated or defensive modal dismissals never trigger `AssertionError` on empty stacks, and migrated `SintAppBar` internally to `Sint.canPop` / `Sint.pop()`.
- **Standalone `MaterialApp` / `CupertinoApp` Host & Widget-Test Compatibility (`Sint.resolveNavigator`)**:
  - Added `Sint.resolveNavigator({String? id, bool rootNavigator = false})`, resolving `SintDelegate.navigatorKey.currentState` in $O(1)$ inside `SintApp` / `SintMaterialApp` / `SintCupertinoApp` and automatically falling back to a mounted host `NavigatorState` when reusable modular widgets are mounted inside a plain `MaterialApp` or `CupertinoApp` (such as standalone package widget tests or hybrid hosts).
  - Guarded `SintRoot.treeInitialized` across `NavigationExtension`, `DialogExtension`, and `BottomsheetExtension` so `Sint.to`, `Sint.off`, `Sint.toNamed`, `Sint.offNamed`, `Sint.offAllNamed`, `Sint.offAndToNamed`, `Sint.until`, `Sint.back`, `Sint.pop`, `Sint.maybePop`, `Sint.canPop`, `Sint.dialog`, and `Sint.bottomSheet` work seamlessly even without `SintRoot`.
- **Snackbar Queue Cancellation Race Fix & Adaptive `SintDesign.auto` on macOS**:
  - Fixed `SnackBarQueue.cancelAllJobs()` (`Sint.closeAllSnackbars()`) to cancel pending queue jobs and clear `_snackbarList` synchronously *before* awaiting `_currentSnackbar?.close()`, preventing queued snackbars from dequeuing and starting new timers during dismissal animations.
  - `SintApp` (`SintDesign.auto`) now selects Cupertino design on both `TargetPlatform.iOS` and `TargetPlatform.macOS`.

### Pillar I & S — `MultiBinder` Dynamic Filter Subscriptions & Typed Dart Errors
- **`MultiBinder` Dynamic `filter` Re-Subscription**: `MultiBindSlot.updateBind` now re-subscribes when `Bind.filter` changes dynamically (matching `Bind.id` updates) and tracks `_wasStarted` consistently across all controllers, resetting cleanly on `dispose()`.
- **Structured Dart Error Types (`only_throw_errors` Compliance)**: Replaced raw `String` throws (and `NoSuchMethodError` misses in `Rx.toJson` / `Rxn.toJson`) with typed `StateError` and `ArgumentError` across `Rx.toJson`, `Rxn.toJson`, `Sint.find`, `SintDelegate` redirect-loop / `popHistory` assertions, and `SintRoot` configuration validation.

## [2.2.0] - 2026-11-14

### Pillar I — Single-Element `MultiBinder` ($O(1)$ Tree Depth), Lifecycle Hardening & Full Scoped DI
- **Single-Element `MultiBinder` (`InheritedModel<Type>`)**: `Binds` now collapses $N$ declarative `Bind` entries into **1 single `MultiBindElement`** instead of folding $2N$ nested `Binder` / `Element` wrappers (**−95%+ widget-tree depth** on large modular `RootBinding` setups), while preserving $O(1)$ `Bind.of<T>(context)` lookups (including nearest-ancestor shadowing across nested `Binder` / `MultiBinder` trees and contract lookups via `Bind.of<Contract>(context)`) and granular per-`Type` rebuild notifications.
- **Lifecycle, Remount & `SmartManagement.keepFactory` Hardening**:
  - Fixed widget-bound `Bind` factories (`Bind.put`, `Bind.putContract`, `Bind.lazyPut`, `Bind.contract`) so `autoRemove` defaults to `!permanent` and route/subtree unmount → remount cleanly re-registers factories without `BindError`.
  - Fixed `SmartManagement.keepFactory` so `Sint.delete` disposes active controller instances while preserving `lazyPut` / `contract` factories (`isPrepared == true`) for subsequent resolutions.
  - Added deterministic circular dependency detection (`StateError` with full resolution chain) and clean stack unwinding across global and `SintScope` containers.
  - Headless `SintController.onReady()` now schedules via microtask in pure `test()` zones without prematurely initializing `WidgetsFlutterBinding`, and calls `ensureVisualUpdate()` when registered during `SchedulerPhase.idle`.
  - Fixed `BindElement.update` (`SintBuilder`) so dynamic `id` / `filter` switches subscribe to the updated `id` and pass the true `oldWidget` to `didUpdateWidget`.
- **Root `Binds` & Route `bindings` + `binds` Composition**: `SintRoot` mounts declarative `binds` and `initialBinding` (`List<Bind>`) directly in the root widget tree, `RouteParser` orders inherited parent `bindings` and `binds` before child entries, and `SintPageRoute` passes a mutable list copy to `SintMiddleware.onBindingsStart`.
- **Async Contract Registration & Scoped Contract Overrides**: Added `Sint.putContractAsync<S, I>()`, `Bind.putAsync<T>()`, `Bind.putContractAsync<S, I>()`, `SintOverride.contract<S, I>()`, `SintOverride.contractValue<S, I>()`, `aliases:` on `SintOverride`, scope-aware `Sint.findAll<S>()` / `Sint.findAt<S>()`, silent $O(1)$ `Sint.isPrepared<S>()`, and automatic subtree isolation for side-by-side sibling `SintScope`s across `SintView<T>`, `Obx`, `Binder`, `MultiBinder`, and `SintBuilder<T>`.

### Pillar S — Glitch-Free & Lazy `Computed`, Single-Slot `Obx`, `everAll` & Collection Hardening
- **Glitch-Free Diamond & Lazy `Computed<T>` (`Sint.computed(..., lazy: true)`)**: Upgraded `Computed<T>` to a tri-color push-dirty / pull-value graph (`clean`, `check`, `dirty`) that eliminates intermediate diamond glitches *both inside and outside `Sint.batch`*, skips downstream recomputations when intermediate `Computed` nodes memoize equal values, and supports `lazy: true` to defer unobserved evaluations in $O(1)$ until `.value`, `.peek`, or an `Obx` listener demands the result.
- **Inline Single-Source Fast Slot (`NotifyData`) & External `Listenable` Reuse**: 1-signal `Obx` widgets and `Computed<T>` instances store their upstream `ListNotifier` and `Disposer` inline with **zero `HashMap`, `HashSet`, or `List` allocations**, and retain external `ValueListenable.rxValue` subscriptions across rebuilds.
- **Zero-Stream `everAll`, `SintStatus.stackTraceOrNull` & Iterative `SintQueue`**:
  - Added synchronous zero-Stream `SintController.everAll(listeners, callback)` worker with automatic `onClose` disposal.
  - Preserved `StackTrace` end-to-end across `RxFuture` and `ErrorStatus` (`SintStatus.stackTraceOrNull`).
  - Converted `SintQueue` from recursive microtask chaining to an iterative FIFO loop safe for deep sequential queues.
- **Reactive Primitives & Single-Notification Collection Ops**:
  - Fixed `Rx.trigger(v)`, `Rx.value` `firstRebuild` semantics, and in-place `Rx.update(...)` notifications; switched mutators (`RxBool.toggle`, `RxInt.+/-`, `RxDouble.+/-`, `RxString.+`) to untracked `.peek` reads so mutations inside reactive scopes never cause self-subscription loops; fixed `RxnBool.operator ^` null safety.
  - Overrode `RxList` (`insert`, `removeAt`, `removeLast`, `removeRange`, `setAll`, `setRange`, `replaceRange`, `fillRange`) and `RxMap` (`update`, `updateAll`, `addEntries`, `addAll`) to emit **1 coalesced notification**, guarded `RxList.addAll` / `RxSet.addAll` against self-aliasing `ConcurrentModificationError`, and added content-checked `assign` / `assignAll` on `RxMap` and `RxSet`.

### Pillar N — Full Navigator 2.0 Middleware Enforcement, Parameter Integrity & Typed Routes
- **Complete Navigator 2.0 Middleware Pipeline & Unknown Redirect Fallback**:
  - Default `redirectDelegate` bridges automatically to synchronous `SintMiddleware.redirect(route)`, and `PageRedirect` properly resolves redirected destination routes even when the target route has no local middlewares.
  - Enforced `runMiddleware` *before* mutating `_activePages` across `off`, `offNamed`, `offNamedUntil`, `toNamedAndOffUntil`, `offUntil`, `backAndtoNamed`, `offAll`, and `offAllNamed`, with safe `unknownRoute` fallback when a middleware redirects to an unregistered path and `UniqueKey` support when `preventDuplicates: false`.
- **Path-over-Query Parameter Precedence, `:param+` Wildcards & Hot-Reload Preservation**:
  - `pathParam` and `routeParam` read strictly from `pathParams`, merged `parameters` gives `pathParams` precedence over query strings (preventing `?id=spoofed` shadowing `:id`), `SintDelegate.refreshRoutes` preserves query parameters across hot reloads, and `RouteTemplate` / `RouteParser` support one-or-more multi-segment `:param+` routes as well as child flattening in standalone `RouteParser(routes:)`.
- **Typed `SintRoute`, Outlets, Standalone Cupertino & Leak-Free Overlays**:
  - Added `SintRoute.uri(...)`, `SintRoute.offAndTo(...)`, full `SintPage` pass-through options, and unified `resolveRoutePath` (`pathParams` + `queryParams`) across all named navigation extensions.
  - Fixed `IndexedRouteBuilder` segment-boundary / `'/'` root tab matching, `RouterOutlet(delegate:)` explicit delegate binding, standalone `Cupertino` default 404 page (no `Scaffold` dependency) + web drag scroll behavior, `Sint.showOverlay` `try / finally` cleanup on `Error` throws, `Transition.size` null-curve safety, `CurvedAnimation` disposal via `animation.drive(CurveTween(...))`, and caller-owned `SintSnackBar.progressIndicatorController` lifecycle safety.

### Pillar T — Reactive `.tr`, Zero-Reassemble `updateLocale` & Lazy Loader Deduplication
- **Reactive `.tr` Inside `Obx` & `Sint.computed`**: `IntlHost` tracks a lightweight `ListNotifier` signal only when `Notifier.instance.isTracking` is `true`, keeping non-reactive `.tr` calls $O(1)$ while updating `Obx` and `Computed` automatically on locale or dictionary updates.
- **Zero-Reassemble `Sint.updateLocale`, Immutable `const` Map Safety & Concurrent Loader Deduplication**:
  - Replaced `WidgetsBinding.performReassemble()` in `Sint.updateLocale` with targeted `SintRoot` + `SintDelegate` + reactive locale signal updates.
  - Defensively copies inner locale maps in `IntlHost` so `Sint.appendTranslations` never throws `UnsupportedError` after `const` `Translations` maps and coalesces multi-locale merges into **1** notification; concurrent `Sint.ensureLocaleLoaded` calls share a single in-flight `Future`.
  - Hardened `.trParams` boundary matching so `@admin` never corrupts `@admin_email` while still matching hyphenated keys like `@user-name`, prevented `PathTranslator` reverse mappings from hijacking canonical route segments, and reset `locale`, `fallbackLocale`, and `pathTranslator` in `Sint.reset()`.

### AI, Headless Entrypoint & Security Hardening
- **Headless Reactive Entrypoint (`package:sint/rx.dart`)**: Lightweight library export exposing `Rx`, `Computed`, `RxFuture`, `SintStatus`, `SintController`, and `ListNotifier` for pure domain/data packages without pulling in UI router widgets.
- **Router, Log & Batch Cycle Hardening**:
  - `sanitizeRouteInformationState` guards Web history state against prototype-pollution keys (`__proto__`, `constructor`), deep nesting (`> 32`), and non-finite numbers; `SintInformationParser` safely handles unmounted `SintRoot` parsing; explicit non-root `initialRoute` is honored on first boot.
  - `PathTranslator` preserves `#fragment` anchors while rejecting `__proto__` segments, and `resolveRoutePath` strips C0/C1/Bidi control characters.
  - `sanitizeSintLogMessage` redacts sensitive query tokens (`api_key`, `id_token`, JWTs) and preserves UTF-16 surrogate boundaries; `ListNotifier.batch` breaks cyclic `Computed` cascades deterministically with full engine recovery.
- **Official `llms.txt` Specification**: Added [`llms.txt`](llms.txt) at the package root with canonical SINT `2.2.0` rules and idioms for AI coding assistants (Cursor, Claude, Gemini, GitHub Copilot, Antigravity).

## [2.1.1] - 2026-11-07

- Add official `pub.dev` discovery `topics`, `repository`, `issue_tracker`, `documentation`, and `@Open-Neom` GitHub Sponsors `funding` metadata, plus production showcase links in `README.md`.

## [2.1.0] - 2026-11-07

### Pillar I — Contract-First Dependency Injection, Multi-Implementation Resolution & Scoped Overrides
- **Contract-First Registration (`Bind.contract`, `Bind.putContract`, `Sint.contract`, `Sint.putContract`) & Multi-Interface Aliasing (`aliases:`)**: Bind a single `_InstanceBuilderFactory` simultaneously under an abstract service contract `S` and its concrete implementation `I extends S` (plus optional `aliases: [InterfaceA, InterfaceB]`), sharing one instance, one `fenix` lifecycle, and one root `Bind` widget without bridge closures (`() => Sint.find<Controller>()`).
- **Multi-Implementation Contract Resolution (`Sint.findAt<S>(index)`, `Sint.findAll<S>()`, `isDefault:`)**: Register multiple implementations of the same core service contract and resolve them from consumer modules by default (`isDefault: true` or first registered), by `tag`, or by deterministic registration index (`findAt` / `findAll`) without importing concrete implementation packages.
- **`SintService` (`permanent: true` by default)**: Dedicated base class for long-lived infrastructure services (`GetxService` retained as a `@Deprecated` migration alias).
- **Scoped Dependency Overrides (`SintScope`, `SintScope.run`, `SintOverride`)**: Override dependencies cleanly within a widget subtree or headless unit test (`SintScope.run`), automatically restoring parent bindings and disposing scoped instances on exit.
- **Imperative `Bindings` & `BindingsBuilder` Support**: Full support for `Bindings` (`void dependencies()`) and inline `BindingsBuilder` on `initialBinding` and `SintPage(binding:)`.

### Pillar S — Zero-Stream Workers, `ValueListenable` Interop, Sealed `SintStatus` & `RxFuture`
- **Native `ValueListenable<T>` Interoperability**: `Rx<T>` / `SintListenable<T>` and `Computed<T>` implement Flutter's `ValueListenable<T>` out of the box; external `ValueListenable` / `ValueNotifier` instances integrate directly inside `Obx` and `Computed` via `.rxValue` and `.toRx()` with automatic conditional-branch pruning.
- **Zero-Stream Synchronous Workers**: `ever`, `once`, `debounce`, and `interval` in `SintController` now dispatch over synchronous `ListNotifier` pointers without allocating `StreamController`s, coalescing multiple synchronous mutations cleanly inside `Sint.batch`.
- **Sealed `SintStatus<T>` & Stale-While-Revalidate `RxFuture<T>`**: Exhaustive Dart 3 `switch` pattern matching (`LoadingStatus`, `SuccessStatus`, `ErrorStatus`, `EmptyStatus`, `CustomStatus`), `SintStatus.refreshing(previousData)`, `RxFuture.reload()`, `RxFuture.revalidate()`, `RxFuture.guard()`, and automatic protection against stale out-of-order async responses.
- **`SintView<T>`**: Typed `StatelessWidget` controller accessor (`GetView<T>` retained as `@Deprecated` alias).

### Pillar N — Global Route Middlewares, Typed `SintRoute` & Router Hot-Path Optimizations
- **`globalMiddlewares` on `SintApp`, `SintMaterialApp`, and `SintCupertinoApp`**: Register cross-cutting `SintMiddleware` guards once at the application root without cloning every `SintPage` across modular route tables.
- **Typed Route Descriptors (`SintRoute<TArgs, TResult>`)**: Compile-time typed route arguments, `pathParams`, `queryParams`, and navigation result futures (`route.to(...)`, `route.off(...)`, `route.page(...)`).
- **Allocation-Free Segment Extraction & `SintTestMode` Query Helpers**: Faster URI segment scanning in `RouteParser` plus `SintTestMode.setTestQueryParameters` / `SintTestMode.queryParam` auto-cleared by `Sint.reset()`.

### Pillar T — $O(1)$ Pre-Resolved Locale Cache, Single-Pass Interpolation & Lazy Bundles
- **Pre-Resolved Locale Dictionary Cache (`IntlHost`)**: `.tr` resolves active and fallback dictionaries in $O(1)$ without per-frame locale string concatenation or regional map scans, automatically invalidating when `Sint.translations`, `locale`, or `fallbackLocale` mutate.
- **Single-Pass `.trParams` & `.trArgs` Interpolation + Automatic `_zero` / `_other` Plurals**: Single-pass `StringBuffer` token scanner eliminates intermediate `String` allocations on Web/mobile and prevents sequential `@param` replacement collisions.
- **Lazy Locale Loaders & Missing-Key Hook**: Added `Sint.registerLazyTranslations`, `Sint.ensureLocaleLoaded`, and `Sint.onMissingTranslationKey`.

### Verified Production Impact (`RootBinding` Contract-First Upgrade on Modular Super-App)

| Metric (50+ Module Production Host) | Legacy 2-Line Bridge | SINT 2.1 (`Bind.contract`) | Improvement |
| --- | ---: | ---: | --- |
| Root `Binds` Flutter `Element`s (Web) | `240` (`252` ancestor depth) | **`142` (`154` ancestor depth)** | **−40.8% (`−98` root `Element`s)** |
| Cold Root `Binds` Mount Median | `1,300.0 µs` (`1.30 ms`) | **`789.7 µs` (`0.79 ms`)** | **1.65× faster (−39.3%)** |
| Root `Binds` Rebuild Median | `630.0 µs` | **`480.1 µs`** | **1.31× faster (−23.8%)** |
| 45-Pair Registration + 1st `Sint.find<Service>()` | `597.51 µs` | **`331.25 µs`** | **1.80× faster (−44.6%)** |

## [2.0.2] - 2026-10-20

### Dependencies & Compatibility (160/160 Pub Points)
- **Update Dependencies to Latest Stable (`material_ui: ^1.8.0`, `cupertino_ui: ^1.1.4`, `web: ^1.1.1`)**: Bumped standalone design and web dependencies to the latest stable releases (`material_ui: ^1.8.0`, `cupertino_ui: ^1.1.4`, `web: ^1.1.1` on `Flutter >=3.47.0 / Dart ^3.13.0`) for full 160/160 pub.dev Pana score.

## [2.0.1] - 2026-10-18

### Bug Fixes (Pillar S — Reactive Collections, Issue #13)
- **Mutable Default Backing Collections for `RxList()`, `RxSet()`, and `RxMap()`**: Fixed an issue where default-constructed `RxList()`, `RxSet()`, and `RxMap()` (or instances seeded with a `const` collection literal) forwarded `const []` / `const {}` directly as the backing collection, causing `UnsupportedError` when calling mutating methods such as `add`, `removeWhere`, or `[]=` (#13). Default constructors now always initialize a mutable, growable backing collection (`<E>[]` / `List<E>.of(initial)`, `<E>{}` / `Set<E>.of(initial)`, `<K, V>{}` / `Map<K, V>.of(initial)`), matching GetX 4.7.3 behavior while preserving explicit unmodifiable/fixed-length named factories (`RxList.unmodifiable`, `RxList.filled`, `RxList.empty`, `RxSet.unmodifiable`, `RxMap.unmodifiable`).

## [2.0.0] - 2026-10-17

### Pillar S — Next-Gen Reactive Engine
- **Incremental `Obx` Subscription Reconciliation ($O(1)$ steady-state rebuilds)**: `ObxReactiveElement` and `Notifier` now maintain a persistent identity map (`Map<ListNotifier, Disposer>`) across builds instead of tearing down and re-subscribing every listener on every widget rebuild. Conditional branches that become inactive are automatically unsubscribed in `finally`, while steady-state rebuilds perform zero `_ListenerEntry` allocations and zero linear `containsListener` scans.
- **Synchronous Batching (`Sint.batch` / `ListNotifier.batch`)**: Coalesce synchronous mutations across multiple `Rx` / `ListNotifier` instances into a single notification wave when the outermost `Sint.batch(() { ... })` block exits.
- **Memoized Derived State (`Sint.computed` / `Computed<T>`) & Untracked Reads (`Sint.untrack` / `rx.peek`)**: First-class computed reactive signal extending `SintListenable<T>`. Automatically tracks upstream `Rx` reads via incremental subscription reconciliation, memoizes the computed value, and only notifies downstream `Obx` / listeners when the recomputed value changes (`!=`). Coalesces diamond dependencies into a single evaluation during `Sint.batch`. Supports dependency-free reads inside reactive scopes via `Sint.untrack(() => ...)` and `rx.peek`.
- **Scoped Controller Reactive Lifecycle (`SintController.computed`, `everSync`, `autoDispose`)**: `SintController` now provides zero-Stream synchronous workers (`everSync`), controller-scoped `computed(...)` signals, and `autoDispose(...)` so derived signals and listeners observing global/external services automatically detach when the controller closes.
- **Unified Collection Semantics (`RxMap` & `RxSet`)**:
  - Override `RxMap.addAll` to apply all key-value changes and fire `refresh()` at most once (instead of once per key via `MapMixin.addAll`).
  - Unify `Set.obs` with `List.obs` and `Map.obs` reference semantics (`RxSet<E>(this)`).
  - Harden `RxSet.addAll`, `SetExtension.assign`, and `SetExtension.assignAll` to snapshot iterables safely and only fire a single `refresh()` when set contents actually change.

### Pillar N — Multi-Level Prefix Trie & Zero-Recompile Route Matching
- **Multi-Level Literal Prefix Trie (`_LiteralTrieNode`)**: Upgrade `RouteParser` from 1st-segment bucketing to a multi-level literal prefix trie that indexes all leading pure-literal segments while preserving exact registration order (`first-wins`). Shared-prefix route tables (e.g. `/api/v1/...`, `/api/v2/...`) now narrow candidates in $O(\text{depth})$ hash lookups.
- **Zero-Recompile `SintPage.copyWith` & Single-Copy `matchRoute`**: `SintPage.copyWith` reuses the pre-compiled `PathDecoded` (`RegExp` + parameter keys) when the route pattern is unchanged, and `RouteParser.matchRoute` allocates each matched `SintPage` once per segment without recompiling route templates on navigation.
- **$O(1)$ Duplicate Route Pattern Detection**: Replace the $O(R^2)$ linear scan in `_warnIfDuplicate` with an $O(1)$ pattern-owner map during route table registration.

### Verified Benchmark Improvements (`1.7.0` → `2.0.0`)

| Scenario (`test/benchmarks/route_benchmark_test.dart`) | 1.7.0 Median (µs/op) | 2.0.0 Median (µs/op) | Improvement |
| --- | ---: | ---: | --- |
| `route.hot.shared.entries=1000.miss=false` (`/api/item999/:id`) | `250.48 µs` | `2.56 µs` | **97.8× faster** ($O(N) \to O(\text{depth})$) |
| `route.hot.shared.entries=1000.miss=true` (`/api/missing/42`) | `235.51 µs` | `1.83 µs` | **128.7× faster** ($O(N) \to O(\text{depth})$) |
| `route.hot.shared.entries=100.miss=false` (`/api/item99/:id`) | `28.39 µs` | `2.61 µs` | **10.9× faster** |
| `route.hot.unique.entries=1000.miss=false` (`/r999/item/:id`) | `4.55 µs` | `2.15 µs` | **2.1× faster** (zero `RegExp` recompile in `matchRoute`) |
| `route.cold.construct_and_first_match.entries=100` | `145.46 µs` | `97.24 µs` | **1.5× faster** ($O(1)$ duplicate pattern check) |

### Migration & Compatibility Policy (`@Deprecated` `Get` Aliases Retained Until `3.0.0`)
- **Zero-Friction GetX Migration (`2.x` Support Window)**: All `@Deprecated` GetX compatibility aliases (`final Get = Sint`, `GetxController`, `GetxService`, `GetMaterialApp`, `GetCupertinoApp`, `GetPage`, `GetPageRoute`, `GetBuilder`, `GetRouterOutlet`, `GetSnackBar`, `GetDialogRoute`, `GetModalBottomSheetRoute`, `GetPageBuilder`, `RouteData.isGetPageRoute`, and `home:`) remain available throughout **SINT `2.x`** with `@Deprecated('... Will be removed in SINT 3.0.0.')` notices so teams migrating from GetX can adopt SINT 2.0 immediately and migrate symbols incrementally.
- **Internal Dead Code Cleanup**: Removed unused internal router prototype files (`route_tree.dart`, `route_matcher.dart`, `route_tree_result.dart`, `route_match_result.dart`, `route_node.dart`), the typo file `obx_reacive_element.dart`, and `Sint.webBack()` (merged into web-safe `Sint.back()`).

## [1.7.0] - 2026-10-17

### Standalone Material & Cupertino Design Systems (Issue #12)
- Add adaptive `SintApp` and `SintApp.router` using standalone `material_ui` and `cupertino_ui` over a single shared `SintRoot`, dependency registry, router, and translation runtime. Automatic presentation uses Cupertino on iOS and Material elsewhere; explicit overrides (`SintDesign.material`, `SintDesign.cupertino`) are available.
- Add typed Material and Cupertino theme configuration (`materialTheme`, `materialDarkTheme`, `materialHighContrastTheme`, `materialHighContrastDarkTheme`, `materialThemeMode`, `cupertinoTheme`, `materialScaffoldMessengerKey`), typed theme queries (`Sint.materialTheme`, `context.materialTheme`, `context.materialTextTheme`, `Sint.cupertinoTheme`, `context.cupertinoTheme`), and runtime theme setters (`Sint.changeMaterialTheme`, `Sint.changeMaterialThemeMode`, `Sint.changeCupertinoTheme`).
- Preserve existing SDK application classes (`SintMaterialApp` and `SintCupertinoApp`). The transitional `SintApp(theme:)` parameter uses the legacy Material host, carries an actionable `@Deprecated` notice, and rejects mixed legacy/standalone theme arguments.
- Enable temporary legacy compatibility bridges (`MaterialUiCompatibilityBridge` / `CupertinoUiCompatibilityBridge`) by default for incremental migration.
- Apply declarative standalone theme updates without replacing the SINT root or controllers, and preserve imperative changes across ordinary parent rebuilds.
- Support standalone `material_ui` widgets in `Sint.dialog`, `Sint.defaultDialog`, `Sint.bottomSheet`, and widen `Sint.snackbar(mainButton:)` to `Widget?` so standalone `material_ui.TextButton` and `cupertino_ui.CupertinoButton` work directly without legacy bridge casts.
- Provide a standalone Material `ScaffoldMessenger` under the Cupertino host and resolve dialog localizations and modal-sheet routes using the active design libraries.
- Raise the package SDK floor to Flutter >=3.44.0 / Dart >=3.12.0 (`material_ui: ">=1.1.1 <1.3.0"`, `cupertino_ui: ">=1.0.0 <1.1.0"`).

### Navigation, Nested Outlets & Overlays (Issue #10)
- Restore and modernize `SintRouterOutlet` (with `@Deprecated` `GetRouterOutlet` alias), `RouterOutlet`, `IndexedRouteBuilder` (with automatic `RouterListener` updates), `RouterListener`, `InheritedNavigator`, `NavKeyExt`, and `PagesListExt` in `lib/navigation/src/ui/widgets/sint_router_outlet.dart` using pure `package:flutter/widgets.dart`.
- Synchronize declarative history with imperative `Navigator` removals and back actions (`SintDelegate`, `SintNavigator`, `SintAppBar`), preserving route results, `PopScope`, middleware, and navigation modes.
- Honor `SintNavigator` `onDidRemovePage` and legacy `onPopPage` callbacks.
- Expand `RouteData.ofRoute` for Flutter dialogs, modal bottom sheets, and overlays.
- Expose `isOverlaid` and `canBack` navigation helpers on `Sint` and `BuildContext`.
- Cancel snackbar timers when removing their overlays without an exit animation.

## [1.6.2] - 2026-09-05

### Correctness and lifecycle
- Mutation-safe synchronous listener dispatch with per-registration disposers, immediate removal, deferred additions and exception-safe nested notification bookkeeping. No listener-list copy per notification.
- Restore the async stream bridge after the last subscriber cancels; close Rx streams idempotently and cancel all upstream `bindStream` subscriptions when the Rx closes.
- `SintListener` uses the latest callback and compares sources by identity, not wrapped-value equality.
- Snapshot lazy/self-referencing iterables before `assignAll` mutation; unchanged lists stay silent and changed Rx maps publish once.
- Make the type-keyed DI registry authoritative; reject ambiguous legacy string keys instead of resolving the wrong type/tag. Capture route ownership by registration generation to protect replacements and revived fenix instances.
- Initialize lazy registrations through `putOrFind`, and harden replacement, reload and lifecycle reentrancy.
- Preserve exact types through the complete `toInitial(keep:)` route/widget teardown without making them permanent. Align `Bind.replace/lazyReplace`, close local bindings, and prevent `onReady` after `onClose`.
- Dispose M route-owned dependencies with O(M) registry work, excluding user lifecycle callbacks; continue cleanup if one callback throws, then propagate its error.
- Register nested route descendants once, remove the correct qualified branch, and share route-template tokenization between matching and URL generation. Handle optional/dotted parameters, custom captures, escaping and separate query/path data.
- Invalidate the route index for all mutations through the exposed route list, including same-length replacements and reorderings.

### Compatibility notes
- Correct the supported SDK floor to Flutter >=3.32.0 / Dart >=3.8.0. The former 3.22/3.4 declaration conflicted with APIs and development dependencies already in use.
- `RouteParser` now snapshots its initial input list. Mutate `parser.routes`, `registeredRoutes`, or use add/remove methods afterward; mutating the original list alias is no longer observed.
- `registeredKeys` retains unambiguous traditional strings and returns opaque handles for collisions. Ambiguous legacy `delete(key:)`, `reload(key:)` and `markAsDirty(key:)` calls throw `StateError`. Prefer typed APIs or handles returned by `registeredKeys`; do not parse type-name prefixes.

### Measurement and tests
- Add adversarial regression tests and actual widget rebuild/cleanup counts; replace the duplicated "targeted rebuild" timing demo.
- Add validated workload outcomes, time-based warmup/calibration, ordered raw batch samples, dispersion and machine/SDK/harness metadata. Batch-average statistics are explicitly not individual-operation p95 latency.
- Cover shared-prefix navigation, real lazy DI chains, complete lifecycle, changed/unchanged collections, synchronous dispatch and asynchronous delivery separately.
- Separate correctness/coverage jobs from serial performance artifact generation. Provide explicit-budget comparison and a macOS profile/release frame-measurement app.

### Corrections to historical performance claims
The tables below are preserved as historical reports, **not validated current performance guarantees**. The old "Depth: 10" test performed a hot flat tagged lookup; its seven-sample "p95" summarized batch means, not per-operation tail latency. The 1.6.1 direct map deletion still left quadratic route-list cleanup. First-segment indexing does not make matching independent of route count for shared-prefix tables. The former BLoC speed multiplier had no equivalent runnable comparison and has been removed from the README. Native JIT measurements also do not establish release, browser or Wasm performance.

## [1.6.1] - 2026-09-02

### Optimization — O(1) Route-Dispose Dependency Injection (Pillar I)
- Stored reified `Type registeredType` in `_InstanceBuilderFactory<S>` to resolve `targetType` in `delete<S>()`.
- Enables direct O(1) removal from `_typeSingl` even when invoked via `RouterReportManager.instance.reportRouteDispose()` without generic type parameters (`S == dynamic`).
- Eradicates the O(N×M) brute-force fallback loop over the entire dependency injection tree upon route exit.

### Reactive Fixes & Collection Hardening (Pillar S)
- **`RxList.assign` & `RxList.assignAll`**: Now conditionally verify existing elements and length before refreshing, preventing unconditional UI rebuild cascades when the incoming collection is identical.
- **`ListExtension.assign` & `assignAll`**: Fixed standard `List<E>` behavior to properly clear the collection before adding new items instead of erroneously appending.
- **`RxSet` Conditional Refresh**: Hardened `clear()`, `removeAll()`, `retainAll()`, and `retainWhere()` to only invoke `refresh()` when the set contents actually change.

### Maintenance & Hygiene
- **Renamed Engine Builder**: Added `lib/state_manager/src/engine/sint_builder.dart`. `get_builder.dart` is preserved and re-exports it with a deprecation notice for seamless backwards compatibility.
- **Filename Typo Fix**: Added `lib/state_manager/src/ui/obx_reactive_element.dart` with correct spelling. `obx_reacive_element.dart` is preserved and re-exports it with a deprecation notice.

### Benchmark Comparison (1.6.0 vs 1.6.1)
Microbenchmarks (median µs/op, Dart VM JIT, 7 rounds × 1k/20k ops):

| Benchmark | 1.6.0 | 1.6.1 | Δ vs 1.6.0 |
|---|--:|--:|--:|
| `Sint.find<T>(tag)` (20k lookups) | 0.0683 | **0.0583** | **−14.6% faster** |
| Deep Lookup `Sint.find` (Depth: 10) | 0.1890 | **0.1556** | **−17.7% faster** |
| Reactive High-Load Audit (30k ops) | 5.6879 | **4.8578** | **−14.6% throughput** |
| Fan-Out (100 listeners) | 0.9177 | **0.9020** | **−1.7% latency** |
| Route Dispose Cleanup (`delete(key)`) | *O(N×M) scan* | **O(1) direct** | **Eliminated scan overhead** |

## [1.6.0] - 2026-08-31

### Feature 1 — Type-Keyed Injection Registry (Pillar I — O5a)
- Replaced string-concatenated instance registry (`"${S.toString()}$tag"`) with a two-tiered Type-indexed registry `Map<Type, Map<String?, _InstanceBuilderFactory>>`.
- Delivers **O(1) type-identity lookup** for `Sint.find<T>()`, eliminating string allocations in hot dependency paths.
- Completely eliminates risk of minification name collisions in web release builds (`dart2js` / WASM).
- Full backwards compatibility with `RouterReportManager` route-lifecycle disposal.

Dependency Lookup Benchmarks (median µs/op, Dart VM JIT, 7 rounds × 1k/20k ops):

| Benchmark | 1.5.0 / 1.5.1 | 1.6.0 | Δ |
|---|--:|--:|--:|
| `Sint.find<T>(tag)` (20k lookups) | 0.6777 | **0.0683** | **−89.9% (~10× speedup)** |
| Deep Lookup `Sint.find` (Depth: 10) | 0.9162 | **0.1890** | **−79.4% (~5× speedup)** |
| `SintController.update()` (p95 latency) | 0.3356 | **0.0636** | **−81.0% (~5.3× consistency)** |
| Reactive High-Load Audit (30k ops) | 5.7302 | **5.6879** | **Optimized throughput** |

### Feature 2 — Reactive Performance & Collection Conditional Refresh (Pillar S)
- **`RxList`**: `[]=`, `remove`, `removeWhere`, `retainWhere`, `clear`, and `length=` now only trigger `refresh()` when the list contents or length actually change.
- **`RxMap`**: `[]=`, `remove`, and `clear` now verify existing keys and values before triggering notifications.
- **`Obx` Stale Dependency Cleanup**: `ObxReactiveElement.build()` now disposes prior frame subscriptions before recording active observables, eliminating phantom rebuilds on conditional UI branches.

### Feature 3 — Synapse Hardening & Error Handling
- **`Notifier.append`**: Wrapped in `try ... finally` to guarantee global synapse state cleanup even when widget builders throw exceptions.
- **`ObxError`**: Formalized as a subclass of Dart's `Error`.
- **`SintListener`**: `didUpdateWidget` now respects dynamically changed callback references.

## [1.5.1] - 2026-08-31

### Refactor & Ecosystem Alignment
- **Log Message Alignment**: Updated router logs from `GetDelegate is created !` and `GetInformationParser is created !` to `SintDelegate is created !` and `SintInformationParser is created !`.
- **Navigation Typedefs & Builders**: Replaced internal `GetPageBuilder` with `SintPageBuilder` (`GetPageBuilder` retained as `@Deprecated` alias for backwards compatibility).
- **Route Data & Observer**: Replaced `isGetPageRoute` with `isSintPageRoute` (`isGetPageRoute` preserved as deprecated getter).
- **Internal Widget & Error Cleanup**: Renamed private `_GetModalBottomSheet` to `_SintModalBottomSheet`, updated exception and error messages in `SintSnackBar` and `SintTickerProviderStateMixin` to remove legacy Get references.

## [1.5.0] - 2026-07-23

Navigation overhaul (Pillar N). All changes are additive and backwards
compatible: existing route tables, `Sint.toNamed('/path')`, `/:param`
routes, `SintPage` and middleware keep working identically.

### Feature 1 — Segment route index (O(k) matching)

`RouteParser` no longer scans the whole flat route list with a regex per
route for every cumulative path (O(segments × routes)). Routes are now
bucketed by their first segment type with the precedence
**literal > param with pattern > simple param > wildcard** (registration
order is preserved inside each bucket), and only candidate buckets are
regex-evaluated. The index rebuilds lazily and is invalidated on
add/remove (including external `routes` mutations via a length guard).
The dead experimental trie (`RouteTree`/`RouteMatcher`) stays untouched
and unused. Baseline in `test/benchmarks/BASELINE_1.4.0.md`.

Route matching (median µs/op, Dart VM JIT, 7 rounds × 1k ops):

| Benchmark                  | 1.4.0   | 1.5.0  | Δ        |
|----------------------------|--------:|-------:|---------:|
| literal match, last of 10  |  4.4390 | 3.6590 | −17.6 %  |
| param match, last of 10    |  7.3280 | 5.0290 | −31.4 %  |
| miss (unknown), 10         |  4.5190 | 1.5910 | −64.8 %  |
| literal match, last of 100 | 14.0920 | 3.3370 | −76.3 %  |
| param match, last of 100   | 25.7190 | 4.9490 | −80.8 %  |
| miss (unknown), 100        | 31.5970 | 1.5430 | −95.1 %  |

### Feature 2 — Extended route syntax

- **Pattern params**: `/user/:id(\d+)` only matches segments satisfying
  the custom constraint.
- **Wildcards**: `/docs/:path*` captures one or more remaining segments,
  `/` separators included.
- **Escaped separator (bug A4)**: the `.` in dotted params (`/file.:ext`)
  is now regex-escaped — it no longer matches any character.
- **Per-segment decoding (bug A2)**: path params are decoded with
  `Uri.decodeComponent` instead of `Uri.decodeQueryComponent` — a literal
  `+` stays a plus and `%2F` decodes to `/` after the segment split.
- **Duplicate route detection**: registering two routes that compile to
  the same pattern logs a warning via `Sint.log` (first-still-wins, no
  exception, backwards compatible).

### Feature 3 — pathParams / queryParams API

- `Sint.toNamed`, `Sint.offNamed` and `Sint.offAllNamed` accept optional
  `pathParams` and `queryParams`:
  `Sint.toNamed('/user/:id', pathParams: {'id': '42'}, queryParams: {'tab': 'posts'})`
  navigates to `/user/42?tab=posts` with correct per-segment encoding.
- `PageSettings.pathParams` / `PageSettings.queryParams` (plus
  `RouteDecoder`, `SintDelegate` and `Sint.pathParams` /
  `Sint.queryParams`) expose path and query parameters SEPARATELY.
  `Sint.parameters` keeps the legacy merged view unchanged.

### Web fixes

- **W1 — Browser back/forward**: `SintDelegate.setNewRoutePath` now diffs
  against the active stack: if the requested URL is already present it
  pops the entries above it (completing their completers through the
  normal pop path) instead of pushing a duplicate.
- **W2 — Public `SintUrlStrategy`**: `SintUrlStrategy.setPath()` /
  `SintUrlStrategy.setHash()` can be called in `main()` before `runApp()`;
  the delegate respects a pre-configured strategy.
- **W3 — State restoration**: `restoreRouteInformation` passes the route
  state instead of a hardcoded `null`, and `SintPage.copyWith` no longer
  loses `restorationId` (self-reference fixed).
- **`SintPage.copyWith` now propagates `preventDuplicateHandlingMode`**
  (latent since 1.3.1) — this activates the fixed
  `popUntilOriginalRoute` branch, now covered by an end-to-end test.

### Middleware fixes

- **M1**: `SintDelegate.runMiddleware` now honors `priority` like
  `MiddlewareRunner` — both pipelines share the same STABLE sort
  (declaration order preserved among equal priorities).
- **M4**: redirect cycles now hit a depth guard (5) with a clear
  `Redirect loop detected` error instead of looping/overflowing, in both
  the delegate pipeline and `PageRedirect`.

### Verification

`flutter test` 272/272 pass (240 from 1.4.0 + 32 new navigation tests);
`dart analyze` 0 errors, no new issues.

**Deferred to a future release**: Type-keyed injection registry
(`Map<Type, Map<String?, _InstanceBuilderFactory>>`) — the string keys of
`_getKey` are an internal protocol shared with `RouterReportManager` and
`registeredKeys` consumers in navigation; migrating them is a larger
cross-cutting change that was not worth destabilizing this release.


## [1.4.0] - 2026-07-23

Performance release — 5 P0 hot-path optimizations with before/after benchmarks
(`test/benchmarks/p0_benchmark_test.dart`, reusable harness in
`test/benchmarks/bench_harness.dart`, 1.3.1 baseline in
`test/benchmarks/BASELINE_1.3.1.md`). Internal changes only; zero public API changes.

- **O1 — No per-notification listener copy**: `ListNotifier._notifyUpdate()` no longer allocates `_updaters!.toList()` on every notification. It now iterates the listener list directly by index, guarded by a mutation version counter; a defensive copy is only paid for the remaining listeners when a reentrant add/remove is detected mid-iteration (`lib/state_manager/src/engine/list_notifier.dart`).
- **O2 — Direct `markNeedsBuild` in Obx**: `ObxReactiveElement.getUpdate()` no longer schedules a microtask per notification (N redundant microtasks per frame). `markNeedsBuild()` is idempotent and Flutter batches dirty elements into the next frame naturally (`lib/state_manager/src/ui/obx_reacive_element.dart`).
- **O3 — Lazy `_updatersGroupIds`**: every `ListNotifier` (each Rx + each controller) used to allocate an eager `HashMap` even when id-groups were never used. The map is now created with `??=` on first `addListenerId()`. Additionally, `dispose()` now disposes and clears the group notifiers, fixing a memory leak found in the audit (`lib/state_manager/src/engine/list_notifier.dart`).
- **O4 — Typed `Notifier.read`**: `void read(dynamic updaters)` → `void read(ListNotifier updaters)`, enabling static dispatch/inlining in AOT and dart2js (`lib/state_manager/src/engine/notifier.dart`).
- **O5 — Single-lookup `Sint.find` & friends**: `find`, `_initDependencies`, `_startController`, `_insert`, `_getDependency`, `markAsDirty`, `putOrFind` and `delete` each performed 2–5 map lookups of the same key; all now resolve the factory in a single lookup. Eager log string interpolation in `_startController` is now gated behind `Sint.isLogEnable` (`lib/injection/src/domain/extensions/injection_extension.dart`).

Before/after (median µs/op, Dart VM JIT, 7 rounds × 20k ops after 2k warmup):

| Benchmark                                | 1.3.1  | 1.4.0  | Δ       |
|------------------------------------------|-------:|-------:|--------:|
| Pure notification (RxInt, 1 listener)    | 0.0193 | 0.0101 | −47.7 % |
| Fan-out (0 listeners)                    | 0.0132 | 0.0077 | −41.7 % |
| Fan-out (1 listener)                     | 0.0188 | 0.0095 | −49.5 % |
| Fan-out (10 listeners)                   | 0.0682 | 0.0262 | −61.6 % |
| Fan-out (100 listeners)                  | 0.6452 | 0.2110 | −67.3 % |
| No listeners (empty path)                | 0.0149 | 0.0065 | −56.4 % |
| `Sint.find` (tagged)                     | 0.5555 | 0.3835 | −31.0 % |
| `SintController.update()` (1 listener)   | 0.0158 | 0.0070 | −55.7 % |

Verified: `flutter test` 238/238 pass (234 existing + 4 new benchmark tests);
`dart analyze` 0 errors, no new issues.


## [1.3.1] - 2026-07-22

Hotfix release — 7 high-severity fixes from the 1.3.0 audit.

- **RxnDouble subtraction**: `RxnDoubleExt.operator -` was adding instead of subtracting (`value = value! + other` → `value = value! - other`).
- **Worker timers on dispose**: `debounce` and `interval` timers are now tracked per controller and cancelled in `onClose()`, so pending callbacks never fire on an already-disposed controller.
- **SintQueue resilience**: A job throwing an `Error` (e.g. `TypeError`, not just `Exception`) no longer freezes the queue forever — the completer always completes with the error and `_active` is always released. `cancelAllJobs()` now completes pending futures with `StateError('Job cancelled')` instead of leaving them hanging.
- **popUntilOriginalRoute**: Fixed inverted condition (`==` → `!=`) that popped the original route itself instead of popping until it became current.
- **offAllNamed / offNamedUntil**: Removed pages now complete their route completers through the standard pop path, instead of leaving the original navigation futures hanging forever.
- **removeLastHistory**: Fixed unconditional self-recursion (stack overflow); it now delegates to the platform implementation (no-op where browser history does not exist).
- **Optional route params**: Routes like `/user/:id?` no longer crash with a null-assert when the optional param is absent (URL `/user`). The path separator is now part of the optional regex group and absent match groups are skipped during parameter parsing.


## Maintenance Notes — 2026-07-09 (unversioned)

Historical entries that were recorded under a duplicated/incorrect version
heading; kept here for traceability.

- Optimize transitions and layout configurations in sint_root.dart.
- Stability and compatibility updates.


## [1.3.0] - 2026-03-11

Vanity URLs & Slug Resolution — The Missing Web Piece.

### Pillar N (Navigation)

- **Vanity / Slug URL Resolution**: Fixed a long-standing GetX limitation where `unknownRoute` never triggered for single-segment URLs like `/serzenmontoya`. The root cause: `RouteParser.matchRoute()` builds cumulative paths (`['/', '/serzenmontoya']`), and since `/` always matches the root route, the tree was never empty — so `unknownRoute` was silently bypassed. SINT now detects when only a parent segment matched but the full URL did not, and correctly returns an empty tree to trigger `unknownRoute`.
- **URL-Preserving `unknownRoute`**: When an unregistered URL triggers `unknownRoute`, SINT now preserves the original URL in the route stack. `Sint.currentRoute` returns the actual requested path (e.g. `/serzenmontoya`) instead of `/not-found`. This enables catch-all resolver pages (like `SlugResolverPage`) to read the original slug and resolve it to the correct content via async lookups.

**Why this matters:** Vanity URLs (`cyberneom.xyz/serzenmontoya`, `cyberneom.xyz/events/burning-your-mind`) are essential for shareable, human-friendly links on the web. Before this fix, these URLs silently redirected to the home page. Now, they correctly route through `unknownRoute` where a resolver page can perform parallel Firestore queries to identify the content type and navigate accordingly.

**GetX comparison:** GetX explicitly documents this as a known limitation: *"any string that starts with '/' will correspond to the '/' route"*. SINT 1.3.0 solves this without breaking existing route matching.

```dart
// Register a catch-all resolver as unknownRoute
SintMaterialApp(
  initialRoute: '/',
  unknownRoute: SintPage(name: '/not-found', page: () => SlugResolverPage()),
  sintPages: [
    SintPage(name: '/', page: () => HomePage()),
    SintPage(name: '/book/:bookId', page: () => BookDetail()),
    // ... registered routes
  ],
)

// In SlugResolverPage — read the original vanity URL
final slug = Sint.currentRoute.replaceFirst('/', '');
// → 'serzenmontoya' (not '/not-found')

// Resolve the slug against your data layer
final match = await SlugRouter.resolve(slug);
// → profile, item, event, band, post, etc.
```

---

## [1.2.2] - 2026-02-28

- **CHANGELOG sync**: Turns out an AI that manages State, Injection, Navigation & Translation still can't manage to update the CHANGELOG *before* hitting publish. Lesson learned. Version and CHANGELOG now walk into pub.dev together, holding hands. It won't happen again. Probably.

---

## [1.2.1] - 2026-02-28

- **README images**: Switched to absolute GitHub raw URLs so images render correctly on pub.dev (`.pubignore` excludes PNGs from the package).

---

## [1.2.0] - 2026-02-28

RESTful Navigation & i18n URL Routing.

133 lines of new code. Zero new dependencies. Pillars N and T upgraded.

### Pillar N (Navigation)

- **RESTful Route Parameters** (Spring Boot-inspired API):
  - `Sint.routeParam` — Primary path parameter value. For route `/book/:bookId` navigated as `/book/abc123`, returns `'abc123'`. Equivalent to Spring Boot's `@PathVariable`.
  - `Sint.pathParam('bookId')` — Named path parameter. Equivalent to `@PathVariable("bookId")`.
  - `Sint.queryParam('page')` — Query parameter from URL. Equivalent to `@RequestParam`.
  - `Sint.queryParamOrDefault('sort', 'recent')` — Query parameter with fallback. Equivalent to `@RequestParam(defaultValue = "recent")`.
  - Full test mode support via `SintTestMode`.
- **`translateEndpoints` flag**: New parameter on `SintMaterialApp` and `ConfigData` that enables automatic i18n URL routing. When `true`, SINT builds a `PathTranslator` from registered translations and routes.
- **`setUrlStrategy()` resilience**: Wrapped in try-catch to handle "URL strategy already set" when the Flutter engine is already initialized — prevents web startup crashes on hot restart.

### Pillar T (Translation)

- **`PathTranslator`** — New class for internationalized URL routing:
  - `canonicalizePath()` — Converts localized URLs to canonical English before route matching. e.g. `/libro/abc123` → `/book/abc123`.
  - `localizePath()` — Converts canonical URLs to the current locale for the browser URL bar. e.g. `/book/abc123` → `/libro/abc123` (ES) or `/livre/abc123` (FR).
  - `extractSegments()` — Automatically extracts static route segments from registered `SintPage` names (skips `:param` segments).
  - Built-in diacritics normalization (`Publicación` → `publicacion`) for clean URLs.
  - Zero-config: built automatically from existing app translations when `translateEndpoints: true`. No external localization file needed.
- **`Sint.pathTranslator`** — Getter/setter on the `SintInterface` to access the URL translator. Stored in `IntlHost` and cleaned up on `SintRoot.onClose()`.
- **`SintInformationParser` integration** — Automatic canonicalization on `parseRouteInformation()` and localization on `restoreRouteInformation()`. Browser URL bar shows localized paths; internal routing uses canonical English.

### Housekeeping

- **Example app**: Added `example/main.dart` demonstrating all four SINT pillars (State, Injection, Navigation, Translation) in a counter app. Targets 160/160 pub points.
- **TickerMode.of deprecation**: Suppressed for cross-SDK compatibility in `RxTickerProviderMixin`.

---

## [1.1.0] - 2026-02-26

The Four Pillars Evolve — Workers, Pattern Matching, Async DI & Web-Safe Navigation.

175 lines of new code. Zero new dependencies. All four pillars upgraded.

### Pillar S (State Management)

- **Reactive Workers**: Added `ever()`, `once()`, `debounce()`, and `interval()` to `SintController`. Built on top of the existing `Rx.listen()` engine with automatic lifecycle management — all subscriptions auto-cancel on `onClose()`.
- **SintStatus Pattern Matching**: Added `.when()` and `.maybeWhen()` exhaustive pattern matching to `SintStatus<T>`, plus convenience getters (`.isLoading`, `.isSuccess`, `.isError`, `.isEmpty`, `.dataOrNull`, `.errorOrNull`). Inspired by Riverpod's `AsyncValue`.
- **SintListener Widget**: New widget that listens to `Rx` changes and executes a callback without rebuilding the widget tree. Equivalent to BLoC's `BlocListener` — ideal for side effects like snackbars, navigation triggers, and logging.

### Pillar I (Injection)

- **`putAsync<S>()`**: Async dependency registration for services that require `Future`-based initialization (SharedPreferences, databases, HTTP clients). Equivalent to GetIt's `registerSingletonAsync`.
- **`InjectionExtension.registeredKeys`**: Exposed registered dependency keys for internal selective cleanup operations.

### Pillar N (Navigation)

- **`SintSnackBarStyle`**: Global snackbar styling via `SintMaterialApp(snackBarStyle: ...)`. Defines default visual properties (colors, margins, durations, position, etc.) that apply to every `Sint.snackbar()` call. Three-level cascade: call-site parameters > global style > hardcoded defaults.
- **Web-Safe `back()`**: Integrated web-aware logic directly into `Sint.back()`. On web, if there's no internal navigation history to pop, it gracefully does nothing instead of crashing — the browser's back/forward arrows handle it.
- **`toInitial()` Hard Reset**: Performs a full app reset — deletes all non-permanent controllers (`onClose()` called on each), then reloads `initialRoute` from scratch. Supports selective preservation via `keep` parameter: `Sint.toInitial(keep: {AuthController})`.
- **`Sint.isWeb`**: Platform detection shortcut.
- **`Sint.showBackButton`**: Returns `false` on web (browser has native arrows), `true` on mobile.
- **Web Fade Transition**: Default `Transition.fade` on web for GPU-light performance (vs heavy Cupertino/Zoom).
- **Web Scroll Behavior**: Enabled drag scrolling for touch, mouse, and trackpad on web by default.
- **Deprecated `webBack()`**: Logic merged into `back()`. Use `Sint.back()` directly.
- **Deprecated `home` property**: In `SintMaterialApp`, `ConfigData`, and `SintRoot`. Use `initialRoute` + `sintPages` instead.

### Pillar T (Translation)

- **`loadTranslations()`**: Async lazy-loading of translations per module/feature. Merges with existing translations without replacing them — built on top of the existing `appendTranslations()` engine.

### Performance (v1.1.0 Benchmarks)

| Pillar | Operation | Avg Time |
|--------|-----------|----------|
| S | Reactive `.obs` update | 0.09 us/op |
| S | Simple `update()` | 0.11 us/op |
| I | `find()` with 10 tags | 1.34 us/find |
| T | `trParams()` interpolation | 2.65 us/op |

---

## [1.0.0] - 2026-02-01

The Birth of SINT (Initial Stable Release).
SINT 1.0.0 is a hard fork and Clean Architecture evolution of GetX (v5.0.0-rc). This version marks the transition from a "do-everything" framework to a "do the right things" infrastructure, focused exclusively on four pillars: State, Injection, Navigation, and Translation.

### Key Architectural Changes

- Massive Code Pruning: Removed 7,766 lines of code (~37.7%) by stripping away non-core features like the HTTP client, animations, and unused string validators.
- Clean Architecture Restructuring: Reorganized the entire codebase into a modular domain/engine/ui structure for every pillar, replacing the legacy flat-file layout.
- Pillar Consolidation: Unified the framework into 5 core modules (core, injection, navigation, state_manager, translation) instead of the original 9+ scattered directories.
- Reactive Sovereignty: Consolidated all reactive types (Rx) into the core/ module and moved platform detection into the navigation/ module where it is actually consumed.

### Compatibility & Migration

- Legacy Bridge: Included a deprecated Get alias to allow a seamless migration for existing apps.
- Single Entry Point: All pillars are now accessible through a single, clean import: `package:sint/sint.dart`.

### Documentation & Global Ready

- Standardized Documentation: Shipped with complete guides for each of the four pillars in 12 languages, ensuring global adoption across the Open Neom ecosystem.
