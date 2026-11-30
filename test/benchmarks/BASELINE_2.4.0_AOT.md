# SINT 2.4.0 AOT Competitor Benchmark Matrix

## Environment & Methodology

| Property | Value |
| --- | --- |
| **Execution Mode** | `Native AOT (dart compile exe)` |
| **Dart SDK** | `3.13.4 (stable) (Tue Sep 15 01:01:15 2026 -0700) on "macos_arm64"` |
| **CPU** | `Apple M4 Pro` (14 cores) |
| **OS** | `macos (Version 27.0.1 (Build 26A434))` |
| **Git Commit** | `b4efe00b` |
| **Sampling** | 5 warmup rounds + 21 timed rounds (median ± MAD) |

> **Transparency Note**: `tool/aot_benchmark.dart` compiles via `dart compile exe` with zero external package dependencies, using self-contained algorithmic models of SINT `ListNotifier`/`Sint.frameBatch`, Flutter `ValueNotifier`, Riverpod `ProviderContainer`+`select`, and BLoC `Cubit` sync broadcast streams. For live Flutter-bound `Sint.frameBatch` / `FrameThrottledRx` / `ValueNotifier` measurements, run `flutter test -j 1 test/benchmarks/high_frequency_benchmark_test.dart`.

## 1. Standard CRUD State Mutations (4-Field Transaction + Derived Total)

2,000 transactions × 20 widget subscribers (19 unrelated + 1 derived total observer).

| Engine | Median (µs) | MAD (µs) | Dispatches / Run | Heap Objects / Run | Speedup vs ValueNotifier |
| --- | ---: | ---: | ---: | ---: | ---: |
| SINT 2.4 (`Sint.batch` + `Computed`) | **164.0** | ±2.0 | 2000 | 0 | **12.56×** |
| Riverpod (`ProviderContainer` + `select`) | **199.0** | ±1.0 | 2000 | 2000 | **10.35×** |
| BLoC / Cubit (`copyWith` + sync broadcast stream) | **911.0** | ±6.0 | 40000 | 2000 | **2.26×** |
| ValueNotifier (4-field unbatched `copyWith`) | **2060.0** | ±18.0 | 140000 | 8000 | **1.00×** |

## 2. High-Frequency 256 Hz → 60 fps Telemetry Bursts

60 VSync frames × 8 bursts/frame × 50 active widget subscribers.

| Engine | Median (µs) | MAD (µs) | Dispatches / Run | Heap Objects / Run | Speedup vs ValueNotifier |
| --- | ---: | ---: | ---: | ---: | ---: |
| SINT 2.4 (`Sint.frameBatch`, VSync 1 flush/frame) | **45.0** | ±1.0 | 3000 | 0 | **7.07×** |
| SINT 2.4 (`FrameThrottledRx`, VSync 1 flush/frame) | **42.0** | ±0.0 | 3000 | 0 | **7.57×** |
| ValueNotifier (unbatched 8 bursts/frame) | **318.0** | ±0.0 | 24000 | 0 | **1.00×** |
| Riverpod (`NotifierProvider`, unbatched) | **318.0** | ±2.0 | 24000 | 480 | **1.00×** |
| BLoC / Cubit (sync broadcast stream, unbatched) | **508.0** | ±3.0 | 24000 | 480 | **0.63×** |

## 3. On-Device LLM Token Streaming (240 tok/s → 60 fps)

60 VSync frames × 4 tokens/frame × 20 chat subscribers accumulating response buffer.

| Engine | Median (µs) | MAD (µs) | Dispatches / Run | Heap Objects / Run | Speedup vs ValueNotifier |
| --- | ---: | ---: | ---: | ---: | ---: |
| SINT 2.4 (`Sint.frameBatch` + `StringBuffer`) | **38.0** | ±0.0 | 1200 | 60 | **3.68×** |
| ValueNotifier (per-token string notify) | **140.0** | ±1.0 | 4800 | 240 | **1.00×** |
| Riverpod (`NotifierProvider`, per-token state) | **142.0** | ±1.0 | 4800 | 480 | **0.99×** |
| BLoC / Cubit (per-token immutable stream) | **181.0** | ±0.0 | 4800 | 480 | **0.77×** |

## 4. Allocations per 1,000 Updates & 10,000 Live Nodes RSS Footprint

Update allocations measured over 100,000 mutations; resident memory measured as `ProcessInfo.currentRss` delta when retaining 10,000 live subscribed state nodes simultaneously.

| Engine | State Allocations / 1,000 Updates | Dispatches / 1,000 Updates | 10,000 Live Nodes RSS Delta |
| --- | ---: | ---: | ---: |
| SINT 2.4 (`Sint.frameBatch`, zero-Stream `Rx`) | **0** | 125 | +0 KiB |
| ValueNotifier (primitive `int`, unbatched) | **0** | 1000 | +512 KiB |
| Riverpod (`NotifierProvider` immutable state) | **1000** | 1000 | +1568 KiB |
| BLoC / Cubit (immutable state + `StreamController`) | **1000** | 1000 | +2688 KiB |

