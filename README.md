# SINT

<p align="center">
  <img src="https://raw.githubusercontent.com/Open-Neom/sint/main/assets/SINT%20-%20Logo%20-%202026.png" alt="SINT Framework" width="240"/>
</p>

<p align="center">
  <strong>State · Injection · Navigation · Translation</strong><br/>
  Extreme-performance, Clean Architecture micro-framework for Flutter — battle-tested on real-time audio DAWs, 3D/VR engines, 256 Hz EEG streams, and on-device LLM inference.
</p>

<p align="center">
  <a href="https://pub.dev/packages/sint"><img src="https://img.shields.io/pub/v/sint.svg?label=sint&color=blue" alt="pub package"/></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-MIT-green.svg" alt="License: MIT"/></a>
  <a href="https://github.com/sponsors/Open-Neom"><img src="https://img.shields.io/badge/Sponsor-GitHub%20Sponsors-ea4aaa?logo=githubsponsors" alt="GitHub Sponsors"/></a>
</p>

<div align="center">

[![English](https://img.shields.io/badge/English-blueviolet?style=flat-square)](#)
[![Spanish](https://img.shields.io/badge/Español-blueviolet?style=flat-square)](documentation/es_ES/README.md)
[![Arabic](https://img.shields.io/badge/العربية-blueviolet?style=flat-square)](documentation/ar_EG/README.md)
[![French](https://img.shields.io/badge/Français-blueviolet?style=flat-square)](documentation/fr_FR/README.md)
[![Portuguese](https://img.shields.io/badge/Português-blueviolet?style=flat-square)](documentation/pt_BR/README.md)
[![Russian](https://img.shields.io/badge/Русский-blueviolet?style=flat-square)](documentation/ru_RU/README.md)
[![Japanese](https://img.shields.io/badge/日本語-blueviolet?style=flat-square)](documentation/ja_JP/README.md)
[![Chinese](https://img.shields.io/badge/中文-blueviolet?style=flat-square)](documentation/zh_CN/README.md)
[![Korean](https://img.shields.io/badge/한국어-blueviolet?style=flat-square)](documentation/kr_KO/README.md)
[![Indonesian](https://img.shields.io/badge/Indonesia-blueviolet?style=flat-square)](documentation/id_ID/README.md)
[![Turkish](https://img.shields.io/badge/Türkçe-blueviolet?style=flat-square)](documentation/tr_TR/README.md)
[![Vietnamese](https://img.shields.io/badge/Tiếng_Việt-blueviolet?style=flat-square)](documentation/vi_VI/README.md)

</div>

---

## The Four Pillars

SINT focuses strictly on four foundational pillars — zero HTTP clients, validators, or unrelated bloat:

| Pillar | Core APIs | Guide |
| --- | --- | --- |
| **S — State** | `SintController`, `Obx`, `ObxSelect`, `.obs`, `Sint.computed`, `Sint.batch`, `Sint.frameBatch`, `FrameThrottledRx`, `RxFuture`, `SintStatus`, `SintView` | [State Docs](documentation/en_US/state_management.md) |
| **I — Injection** | `Bind.contract`, `Bind.putContract`, `Sint.put`, `Sint.lazyPut`, `Sint.find`, `Sint.findAll`, `SintScope`, `SintService` | [Injection Docs](documentation/en_US/injection_management.md) |
| **N — Navigation** | `SintApp`, `SintPage`, `SintRoute`, `SintRouterOutlet`, `globalMiddlewares`, `Sint.toNamed`, `Sint.maybePop`, `Sint.canPop`, `Sint.pop`, `pathParams`, `queryParams` | [Navigation Docs](documentation/en_US/navigation_management.md) |
| **T — Translation** | `.tr`, `.trParams`, `Translations`, `Sint.updateLocale`, `Sint.registerLazyTranslations`, `translateEndpoints` | [Translation Docs](documentation/en_US/translation_management.md) |

---

## Battle-Tested on Extreme-Performance Platforms ([Open Neom](https://github.com/Open-Neom))

Most Flutter state/DI libraries are designed around CRUD forms. **SINT is engineered and proven in production across Open Neom's `70+` modular Clean Architecture packages**, powering applications that continuously push Flutter's frame budget to the limit:

| Production Workload | Open Neom Platforms | How SINT Keeps 60–120 FPS |
| --- | --- | --- |
| **Audio DAW, VST & Real-Time DSP** | `neom_daw`, `neom_vst`, `neom_generator`, [Cyberneom](https://cyberneom-edd2d.web.app) | `Sint.frameBatch` & `FrameThrottledRx` coalesce high-rate playheads, VU meters, and synth automation into **1 UI flush per VSync** with zero heap allocations. |
| **3D / VR & Flutter GPU Scenes** | `vrlizate`, `vrlizate_scene`, `neom_vr` | Fine-grained `Obx` / `ObxSelect` isolates HUD overlays from high-frequency camera and controller poses while `SintScope` manages multi-viewport isolation. |
| **Real-Time EEG & Biofeedback** | `neom_eeg`, `cyberneom` | 256 Hz multi-channel biosignal bursts coalesce cleanly to display refresh (`8×` fewer UI dispatches) without allocating `StreamController`s or `Timer`s. |
| **On-Device Edge AI & LLM Streaming** | [Itzli](https://itzli-app.web.app), `saia_edge`, `saia_gguf` | High-throughput token streams (50–100+ tok/s) update chat buffers cleanly via `Sint.frameBatch` while `Bind.contract` swaps local vs. cloud inference backends cleanly. |
| **Large Modular Ecosystems & Web/Wasm** | `neom_craft_workspace`, [EMXI](https://emxi-9c5b5.web.app), [Gigmeout](https://gig-me-out.web.app) | Single-element `MultiBinder` ($O(1)$ widget-tree depth), reified `Type`-keyed DI (100% Web/Wasm minification-safe), and Multi-Level Prefix Trie routing. |

---

## What's New in 2.4.0

1. **iOS Edge-Only Back Gesture Default (`limitedSwipe: true`) & Global `SintApp.customTransition` ([#20](https://github.com/Open-Neom/sint/issues/20))**:
   - iOS interactive back swipes now default to the leading screen edge (`limitedSwipe: true`), so horizontal `PageView` and card swipes work seamlessly out of the box without competing with route pops. Opt into full-screen back swipe globally via `SintApp(limitedSwipe: false)` or per route via `SintPage(limitedSwipe: false)`, and tune the edge zone directly with `gestureWidth`.
   - `SintApp(customTransition: ...)` now activates cleanly even when `defaultTransition` is omitted, and `SintBackGestureDetector` uses granular `MediaQuery.paddingOf(context)`.
2. **Zero-Stream Reactive Workers on `SintService` (`SintWorkersMixin`) ([#16](https://github.com/Open-Neom/sint/issues/16))**:
   - `SintService` now shares SINT's zero-Stream synchronous worker engine with `SintController` (`ever`, `everAll`, `everSync`, `once`, `debounce`, `interval`, `computed`, `frameThrottled`, `rxFuture`, `autoDispose`), with automatic teardown in `onClose()` and zero heap allocations when unused.
3. **Expanded 12-Rule `sint:migrate` & `sint:audit` CLIs ([#15](https://github.com/Open-Neom/sint/issues/15))**:
   - Rewrites `SnackPosition.BOTTOM` / `SnackPosition.TOP` → `SnackPosition.bottom` / `SnackPosition.top` and `GetSingleTickerProviderStateMixin` / `GetTickerProviderStateMixin` → Flutter's native mixins safely outside comments and strings.
   - Adds `sint_no_get_platform` (`WARN`, guiding to `kIsWeb` / `defaultTargetPlatform`) and `pubspec_intl_version` (`WARN`, flagging `intl <0.20` pins incompatible with `material_ui ^1.11.1`).
4. **Reproducible Native AOT Competitor Benchmark Matrix ([#18](https://github.com/Open-Neom/sint/issues/18))**:
   - New zero-dependency `dart compile exe` benchmark runner (`tool/aot_benchmark.dart` + [`BASELINE_2.4.0_AOT.md`](test/benchmarks/BASELINE_2.4.0_AOT.md)) comparing SINT against `ValueNotifier`, Riverpod, and BLoC across CRUD transactions (**12.56×** vs unbatched `ValueNotifier`), 256 Hz telemetry (**7.57×** with `FrameThrottledRx`), 240 tok/s on-device LLM streaming (**3.68×** vs `ValueNotifier`, **4.76×** vs BLoC), and 10,000-node RSS / allocation counts.
5. **Large GetX Migration Guide & Brazilian Portuguese (`pt_BR`) Parity ([#17](https://github.com/Open-Neom/sint/issues/17), [#19](https://github.com/Open-Neom/sint/pull/19), [#14](https://github.com/Open-Neom/sint/issues/14))**:
   - Merged community guide [`docs/MIGRATING_LARGE_GETX_APPS.md`](docs/MIGRATING_LARGE_GETX_APPS.md) and elevated all five [`documentation/pt_BR/`](documentation/pt_BR/README.md) guides to full SINT `2.4.0` parity.

### Previous 2.x Milestones

- **`2.3.0`**: High-frequency real-time UI primitives (`Sint.frameBatch`, `FrameThrottledRx`, `ObxSelect`), built-in `dart run sint:migrate` & `dart run sint:audit` CLIs, `Sint.findOrPut`, `Sint.argumentsAs<T>()`, and built-in 4-pillar runtime diagnostics (`Sint.diagnostics` + `ext.sint.*` VM Service Extensions).
- **`2.2.2`**: Flutter 3.50 / Dart 3.14 clean static analysis (`160/160` pub points readiness), decoupled 49 legacy SDK material/cupertino imports, leak-free `Sint.snackbar()`, `const` transitions, standalone `SintAppBar` parity, and `Bind.put` dynamic-type hardening.
- **`2.2.1`**: Full `Navigator`-free APIs (`Sint.maybePop`, `Sint.canPop`, safe `Sint.pop`), automatic `MaterialApp`/`CupertinoApp` widget-test fallback via `Sint.resolveNavigator`, and synchronous snackbar queue cancellation.
- **`2.2.0`**: Single-element `MultiBinder` ($O(1)$ widget depth), glitch-free & lazy `Computed`, single-slot `Obx`, reactive `.tr` with zero-reassemble `Sint.updateLocale`, unified Navigator 2.0 `SintMiddleware` guards, `Sint.putContractAsync`, `package:sint/rx.dart`, and [`llms.txt`](llms.txt).
- **`2.1.0`**: Contract-first DI (`Bind.contract` / `Bind.putContract` / `aliases:`), `SintScope`, zero-Stream synchronous workers, `ValueListenable` interop, `RxFuture<T>` + sealed `SintStatus<T>`, `globalMiddlewares`, typed `SintRoute<TArgs, TResult>`, and $O(1)$ pre-resolved locale cache.
- **`2.0.0`**: Standalone design systems (`SintApp` for `material_ui` / `cupertino_ui`), incremental $O(1)$ `Obx` + `Sint.batch` + `Sint.computed`, Multi-Level Prefix Trie router (**97.8× speedup**), and `SintRouterOutlet`.

---

## Quick Start

```yaml
dependencies:
  sint: ^2.4.0
```

```dart
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sint/sint.dart';

class TelemetryController extends SintController {
  final sampleHz = 0.obs;
  final channel = 'Fp1'.obs;

  // VSync-throttled derived signal (auto-disposed on route close)
  late final uiSample = frameThrottled(sampleHz);
  late final label = computed(() => '${channel.value}: ${uiSample.value} Hz');

  /// Called at 256 Hz from a native DSP/EEG/WebSocket callback:
  void onHardwarePacket(int hz) => Sint.frameBatch(() {
    sampleHz.value = hz; // Coalesced to 1 UI flush per VSync frame!
  });
}

void main() => runApp(
  SintApp(
    materialTheme: ThemeData(),
    initialRoute: '/',
    sintPages: [
      SintPage(
        name: '/',
        binds: [Bind.put(TelemetryController())],
        page: () {
          final c = Sint.find<TelemetryController>();
          return Scaffold(
            body: Center(
              child: Obx(
                () => Text(c.label.value),
                debugLabel: 'telemetry-readout',
              ),
            ),
            floatingActionButton: FloatingActionButton(
              onPressed: () => c.onHardwarePacket(c.sampleHz.peek + 1),
              child: const Text('+'),
            ),
          );
        },
      ),
    ],
  ),
);
```

### 30-Second Golden Rules

| Scenario | Recommended SINT 2.4 Idiom | Why |
| --- | --- | --- |
| **Dismiss dialog / bottom sheet** | `Sint.pop(result)` | Pops the active overlay without accidentally popping the underlying page route. |
| **Pop a page route** | `Sint.back(result: value)` or `Sint.maybePop(value)` | Honors `PopScope` and safely handles root routes. |
| **Bind interface + controller** | `Bind.contract<AuthService, AuthController>(() => AuthController(), fenix: true)` | Single shared factory; eliminates manual 2-line closure bridges. |
| **Multi-field synchronous update** | `Sint.batch(() { a.value = 1; b.value = 2; })` | Recomputes `Computed` and rebuilds `Obx` once instead of $N$ times. |
| **High-frequency stream (60–1000 Hz)** | `Sint.frameBatch(...)` or `controller.frameThrottled(rx)` | Caps UI notifications at display VSync with zero `Stream`/`Timer` allocations. |
| **Slice of a complex `Rx<Model>`** | `ObxSelect(selector: () => m.value.field, builder: ...)` | Rebuilds only when the selected field changes. |

---

## Architectural Positioning & Benchmarks

### Why SINT 2.x is Not GetX (And Why Context-Free is Clean Architecture)

GetX was criticized for bundling unrelated utilities (`GetConnect` HTTP/sockets, string validators), using `Type.toString()` keys that broke under Web/Wasm minification, leaking conditional `Obx` listeners, and lacking batching or computed signals. **SINT replaces those internals completely** with:

1. **Strict 4-Pillar Scope (`S · I · N · T`)**: Clean Architecture boundaries (`domain`, `engine`, `router`, `ui`) with zero unrelated bloat.
2. **Reified `Type`-Keyed DI & $O(M)$ Route Teardown**: Safe under Web/Wasm minification; route-owned controllers, `computed`, and `frameThrottled` signals auto-dispose deterministically on route pop.
3. **Zero-Stream Synchronous & VSync Signals**: `StreamController` is allocated lazily only if `.stream`/`.listen` is accessed; `Obx`, `ObxSelect`, `Computed`, `Sint.batch`, `Sint.frameBatch`, and `ever` run on synchronous pointer lists.
4. **Why Context-Free APIs (`Sint.toNamed`, `Sint.find`, `.tr`) Are Safe by Design**: Navigation, overlays, and localization belong to the root application host, not leaf widgets. Threading `BuildContext` into controllers or async callbacks couples domain logic to the UI tree and triggers `use_build_context_synchronously` bugs after `await` gaps.

### Solving the 4 Pillars: Engineering Velocity & Audit Surface

Building an equivalent 4-pillar feature (Reactive State + Derived Value + Scoped DI + Parameterized Route + i18n + Snackbar):

| Dimension | **SINT 2.4** | **BLoC Stack** (`bloc` + `get_it` + `go_router` + `intl`) | **Riverpod Stack** (`riverpod` + `go_router` + `intl`) | **Provider Stack** (`provider` + `go_router` + `intl`) | **Legacy GetX** |
| --- | --- | --- | --- | --- | --- |
| **Packages to Maintain & Audit** | **1 (`sint`)** | 5+ external packages | 4+ packages + `build_runner` | 4+ external packages | 1 (bloated with HTTP/utils) |
| **Files Touched per Feature** | **1–2 files** | 5–6 files | 4–5 files (`.g.dart`, `.arb`) | 4 files | 1–2 files |
| **Codegen (`build_runner`)** | **0 generated files** | Optional (`freezed`/`injectable`) + ARB | Required (`.g.dart` + ARB) | ARB codegen | 0 generated files |
| **Feature Boilerplate (LoC)** | **~35 LoC** | **~165 LoC** *(4.7× more)* | **~115 LoC** *(3.3× more)* | **~105 LoC** *(3.0× more)* | ~40 LoC |
| **High-Frequency Frame Coalescing** | **Native (`Sint.frameBatch`, `FrameThrottledRx`, `ObxSelect`)** | Manual RxDart / debounce | Manual `select` / stream throttle | Manual throttle + `Selector` | None |
| **DI ↔ Router Lifecycle (I ↔ N)** | **Native ($O(M)$ auto-dispose on route pop)** | Manual `BlocProvider` / `GetIt` | Coupled to widget unmount | Coupled to `BuildContext` | $O(N \times M)$ scan / string keys |
| **Route Matching (N)** | **Multi-Level Prefix Trie ($O(\text{depth})$)** | External (`go_router`) | External (`go_router`) | External (`go_router`) | Linear / 1st-segment regex |
| **Flutter 3.47+ Standalone UI** | **Native (`SintApp`)** | Manual host setup | Manual host setup | Manual host setup | Unsupported |

### Verified Benchmarks ([`BASELINE_2.4.0_AOT.md`](test/benchmarks/BASELINE_2.4.0_AOT.md) · [`high_frequency_benchmark_test.dart`](test/benchmarks/high_frequency_benchmark_test.dart) · [`four_pillars_benchmark_test.dart`](test/benchmarks/four_pillars_benchmark_test.dart))

| Workload | SINT 2.4 Median | Baseline / Alternative Median | Result |
| --- | ---: | ---: | --- |
| **Native AOT — 256 Hz Telemetry** (`dart compile exe`, 60 Frames × 8 Bursts × 50 Subs) | **`42.0 µs`** (`FrameThrottledRx`)<br/>**`45.0 µs`** (`Sint.frameBatch`) | `318.0 µs` (`ValueNotifier` / Riverpod)<br/>`508.0 µs` (BLoC / Cubit stream) | **8× fewer dispatches · 0 heap objects**<br/>**7.57×** vs `ValueNotifier`/Riverpod · **12.1×** vs BLoC |
| **Native AOT — 240 tok/s On-Device LLM Stream** (60 Frames × 4 tok/frame × 20 Subs) | **`38.0 µs`** (`Sint.frameBatch`, 1,200 disp.) | `140.0 µs` (`ValueNotifier`, 4,800 disp.)<br/>`142.0 µs` (Riverpod) · `181.0 µs` (BLoC) | **4× fewer UI dispatches**<br/>**3.68×** vs `ValueNotifier` · **4.76×** vs BLoC |
| **Native AOT — Standard CRUD Transaction** (2,000 × 4-field updates, 20 Widgets) | **`164.0 µs`** (`Sint.batch` + `Computed`, 0 alloc) | `199.0 µs` (Riverpod `select`)<br/>`911.0 µs` (BLoC) · `2,060 µs` (`ValueNotifier`) | **12.56×** vs unbatched `ValueNotifier`<br/>**5.55×** vs BLoC · **1.21×** vs Riverpod `select` |
| **Native AOT — 10,000 Live Subscribed Nodes RSS** | **`+0 KiB`** (zero-Stream single-slot `Rx`) | `+512 KiB` (`ValueNotifier`)<br/>`+1,568 KiB` (Riverpod) · `+2,688 KiB` (BLoC) | **Zero per-signal `StreamController` overhead** |
| **Pillar N** — 1,000 Shared-Prefix Routes (`/api/item999/:id`) | **`2.56 µs/op`** (Multi-Level Trie) | `250.48 µs/op` (1st-segment / linear regex scan) | **97.8× faster** ($O(\text{depth})$ constant scaling) |
| **Full S·I·N·T Cycle** (Route Match + `Sint.find` + `batch`/`computed` + `.trParams`) | **`3.57 µs/op`** | — | **~280,000 complete 4-pillar cycles/sec** |

---

## Migrating from GetX in 60 Seconds

Use the built-in CLI to preview and apply a safe migration + architectural audit:

```bash
# 1. Preview every change & architectural finding without touching disk:
dart run sint:migrate . --dry-run

# 2. Apply pubspec.yaml and Dart symbol rewrites (Get* -> Sint*, getPages -> sintPages):
dart run sint:migrate . --apply

# 3. Run read-only architectural linting in CI (12 rules, exits 1 on warnings):
dart run sint:audit . --fail-on-warnings --strict

# 4. Export JSON diagnostics for CI pipelines:
dart run sint:audit . --json
```

> **Zero-breaking-change compatibility in `2.x`**: All `@Deprecated` `Get*` aliases (`Get`, `GetxController`, `GetMaterialApp`, `GetPage`, `GetBuilder`, `GetRouterOutlet`) remain functional throughout `2.x` so teams can migrate incrementally before `3.0.0`.

---

## Runtime Diagnostics (`Sint.diagnostics`)

Inspect all four pillars live in debug/profile mode with zero release overhead:

```dart
// 1. Profile Obx / ObxSelect rebuild hot-spots:
Sint.diagnostics.enableRebuildTracking = true;
print(Sint.diagnostics.rebuildStats()); // Ordered descending by rebuild count

// 2. Capture a unified JSON-serializable 4-pillar snapshot:
final snapshot = Sint.diagnostics.snapshot();
```

In debug and profile builds (`!kReleaseMode`), `SintRoot` automatically registers five Dart VM Service Extensions (`ext.sint.getSnapshot`, `ext.sint.getDependencies`, `ext.sint.getRoutes`, `ext.sint.getLocalization`, `ext.sint.getRebuildStats`) for Flutter DevTools and custom telemetry dashboards.

---

## Documentation & Resources

- **Pillar Guides**: [State](documentation/en_US/state_management.md) · [Injection](documentation/en_US/injection_management.md) · [Navigation](documentation/en_US/navigation_management.md) · [Translation](documentation/en_US/translation_management.md)
- **AI Coding Assistant Reference**: [llms.txt](llms.txt)
- **Standalone Material / Cupertino Migration**: [MIGRATION_DESIGN_SYSTEMS.md](MIGRATION_DESIGN_SYSTEMS.md)
- **Large GetX App Migration Guide**: [docs/MIGRATING_LARGE_GETX_APPS.md](docs/MIGRATING_LARGE_GETX_APPS.md)
- **Benchmarks & Methodology**: [test/benchmarks/README.md](test/benchmarks/README.md) · [performance/README.md](performance/README.md)
- **Release History & Roadmap**: [CHANGELOG.md](CHANGELOG.md) · [ROADMAP.md](ROADMAP.md)

---

## Supporting SINT

SINT is MIT-licensed and maintained by [Open Neom](https://github.com/Open-Neom), where it powers `70+` Clean Architecture packages across audio DSP, VR/3D, neurotech/EEG, edge AI, and cross-platform Web/Wasm apps ([EMXI](https://emxi-9c5b5.web.app), [Gigmeout](https://gig-me-out.web.app), [Cyberneom](https://cyberneom-edd2d.web.app), [Itzli](https://itzli-app.web.app)).

If SINT saves engineering time for you or your team, consider supporting ongoing development through [**GitHub Sponsors**](https://github.com/sponsors/Open-Neom).

---

## License

Released under the [MIT License](LICENSE). Part of the [Open Neom](https://github.com/Open-Neom) ecosystem.
