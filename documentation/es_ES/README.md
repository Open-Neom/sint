# SINT

<p align="center">
  <img src="https://raw.githubusercontent.com/Open-Neom/sint/main/assets/SINT%20-%20Logo%20-%202026.png" alt="SINT Framework" width="240"/>
</p>

<p align="center">
  <strong>State · Injection · Navigation · Translation</strong><br/>
  Micro-framework de rendimiento extremo y Clean Architecture para Flutter — probado en producción en DAWs de audio, motores 3D/VR, señales EEG a 256 Hz e inferencia LLM en dispositivo.
</p>

<p align="center">
  <a href="https://pub.dev/packages/sint"><img src="https://img.shields.io/pub/v/sint.svg?label=sint&color=blue" alt="pub package"/></a>
  <a href="../../LICENSE"><img src="https://img.shields.io/badge/license-MIT-green.svg" alt="License: MIT"/></a>
  <a href="https://github.com/sponsors/Open-Neom"><img src="https://img.shields.io/badge/Sponsor-GitHub%20Sponsors-ea4aaa?logo=githubsponsors" alt="GitHub Sponsors"/></a>
</p>

---

## Los Cuatro Pilares

SINT se enfoca estrictamente en cuatro pilares fundamentales — sin clientes HTTP, validadores ni código innecesario:

| Pilar | APIs Principales | Guía |
| --- | --- | --- |
| **S — State** | `SintController`, `Obx`, `ObxSelect`, `.obs`, `Sint.computed`, `Sint.batch`, `Sint.frameBatch`, `FrameThrottledRx`, `RxFuture`, `SintStatus`, `SintView` | [Documentación de Estado](state_management.md) |
| **I — Injection** | `Bind.contract`, `Bind.putContract`, `Sint.put`, `Sint.lazyPut`, `Sint.find`, `Sint.findAll`, `SintScope`, `SintService` | [Documentación de Inyección](injection_management.md) |
| **N — Navigation** | `SintApp`, `SintPage`, `SintRoute`, `SintRouterOutlet`, `globalMiddlewares`, `Sint.toNamed`, `Sint.maybePop`, `Sint.canPop`, `Sint.pop`, `pathParams`, `queryParams` | [Documentación de Navegación](navigation_management.md) |
| **T — Translation** | `.tr`, `.trParams`, `Translations`, `Sint.updateLocale`, `Sint.registerLazyTranslations`, `translateEndpoints` | [Documentación de Traducción](translation_management.md) |

---

## Probado al Límite en Plataformas de Alto Rendimiento ([Open Neom](https://github.com/Open-Neom))

La mayoría de librerías de estado en Flutter están pensadas para formularios CRUD. **SINT está diseñado y validado en producción a través de los más de `70` módulos modulares de Open Neom**, donde las plataformas llevan el presupuesto de frames de Flutter al límite real:

| Carga de Producción | Plataformas Open Neom | Cómo SINT Sostiene 60–120 FPS |
| --- | --- | --- |
| **Audio DAW, VST y DSP en Tiempo Real** | `neom_daw`, `neom_vst`, `neom_generator`, [Cyberneom](https://cyberneom-edd2d.web.app) | `Sint.frameBatch` y `FrameThrottledRx` agrupan playheads, medidores VU y automatización DSP en **1 solo flush por VSync** sin asignaciones en heap. |
| **Escenas 3D / VR y Flutter GPU** | `vrlizate`, `vrlizate_scene`, `neom_vr` | `Obx` y `ObxSelect` aíslan los HUDs frente a telemetría de cámara/controladores de alta tasa, mientras `SintScope` aísla múltiples viewports. |
| **EEG en Tiempo Real y Biofeedback** | `neom_eeg`, `cyberneom` | Ráfagas multicanal de 256 Hz se agrupan limpiamente al refresco de pantalla (**8× menos dispatches a UI**) sin crear `StreamController`s ni `Timer`s. |
| **IA Local (Edge AI) y Streaming LLM** | [Itzli](https://itzli-app.web.app), `saia_edge`, `saia_gguf` | Flujos de 50–100+ tokens/s actualizan buffers de chat sin jank mediante `Sint.frameBatch`, mientras `Bind.contract` intercambia motores locales o en la nube. |
| **Ecosistemas Modulares y Web/Wasm** | `neom_craft_workspace`, [EMXI](https://emxi-9c5b5.web.app), [Gigmeout](https://gig-me-out.web.app) | `MultiBinder` de un solo `Element` ($O(1)$ de profundidad), DI por `Type` reificado (100% seguro ante minificación Web/Wasm) y Router Trie Multinivel. |

---

## Novedades en 2.4.0

1. **Gesto de Retroceso Limitado al Borde en iOS por Defecto (`limitedSwipe: true`) y `SintApp.customTransition` Global ([#20](https://github.com/Open-Neom/sint/issues/20))**:
   - En iOS el gesto interactivo de retorno usa por defecto únicamente el borde inicial (`limitedSwipe: true`), evitando interceptar arrastres horizontales dentro de `PageView` o tarjetas. El gesto en pantalla completa sigue disponible con `SintApp(limitedSwipe: false)` o `SintPage(limitedSwipe: false)`.
   - `SintApp(customTransition: ...)` ahora entra en vigor automáticamente incluso sin especificar `defaultTransition`.
2. **Workers Reactivos Zero-Stream en `SintService` (`SintWorkersMixin`) ([#16](https://github.com/Open-Neom/sint/issues/16))**:
   - `SintService` comparte ahora el mismo motor síncrono de workers que `SintController` (`ever`, `everAll`, `everSync`, `once`, `debounce`, `interval`, `computed`, `frameThrottled`, `rxFuture`, `autoDispose`), con limpieza automática en `onClose()` y cero asignaciones si no se usan.
3. **CLIs `sint:migrate` y `sint:audit` Expandidos a 12 Reglas ([#15](https://github.com/Open-Neom/sint/issues/15))**:
   - Reescribe además `SnackPosition.BOTTOM/TOP` → `SnackPosition.bottom/top` y `GetSingleTickerProviderStateMixin` / `GetTickerProviderStateMixin` → mixins nativos de Flutter.
   - Añade las reglas `sint_no_get_platform` (`WARN`, guiando a `kIsWeb` / `defaultTargetPlatform`) y `pubspec_intl_version` (`WARN`, detectando pins `intl <0.20` incompatibles con `material_ui ^1.11.1`).
4. **Matriz de Benchmarks AOT Reproducible ([#18](https://github.com/Open-Neom/sint/issues/18)), Guía para Grandes Apps GetX ([#17](https://github.com/Open-Neom/sint/issues/17)) y Docs `pt_BR` ([#14](https://github.com/Open-Neom/sint/issues/14))**:
   - Nuevo runner nativo AOT (`dart compile exe tool/aot_benchmark.dart`) comparando SINT vs `ValueNotifier`, Riverpod y BLoC en CRUD, telemetría 256 Hz, streaming LLM 240 tok/s y memoria RSS de 10,000 nodos ([`BASELINE_2.4.0_AOT.md`](../../test/benchmarks/BASELINE_2.4.0_AOT.md)).
   - Guía comunitaria [`docs/MIGRATING_LARGE_GETX_APPS.md`](../../docs/MIGRATING_LARGE_GETX_APPS.md) y actualización completa de los 5 documentos en [`documentation/pt_BR/`](../pt_BR/README.md).
5. **Primitivas de Alta Frecuencia (`Sint.frameBatch`, `FrameThrottledRx`, `ObxSelect`) y Diagnóstico (`Sint.diagnostics` / `ext.sint.*`)**:
   - Coalescencia alineada a VSync, `Sint.findOrPut<T>()`, `Sint.argumentsAs<T>()`, hook `Sint.diagnostics.onRebuild` y extensiones VM Service para Flutter DevTools.

---

## Inicio Rápido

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

  late final uiSample = frameThrottled(sampleHz);
  late final label = computed(() => '${channel.value}: ${uiSample.value} Hz');

  /// Invocado a 256 Hz desde un callback nativo DSP/EEG/WebSocket:
  void onHardwarePacket(int hz) => Sint.frameBatch(() {
    sampleHz.value = hz; // Agrupado en 1 solo flush de UI por frame VSync
  });
}
```

---

## Benchmarks Verificados ([`BASELINE_2.4.0_AOT.md`](../../test/benchmarks/BASELINE_2.4.0_AOT.md) · [`high_frequency_benchmark_test.dart`](../../test/benchmarks/high_frequency_benchmark_test.dart) · [`four_pillars_benchmark_test.dart`](../../test/benchmarks/four_pillars_benchmark_test.dart))

| Carga de Trabajo | Mediana SINT 2.4 | Mediana Alternativa / Línea Base | Resultado |
| --- | ---: | ---: | --- |
| **AOT Nativo — Telemetría 256 Hz** (60 Frames × 8 Ráfagas × 50 Subs) | **`42.0 µs`** (`FrameThrottledRx`)<br/>**`45.0 µs`** (`Sint.frameBatch`) | `318.0 µs` (`ValueNotifier` / Riverpod)<br/>`508.0 µs` (BLoC / Cubit stream) | **8× menos dispatches · 0 objetos en heap**<br/>**7.57×** vs `ValueNotifier`/Riverpod · **12.1×** vs BLoC |
| **AOT Nativo — Streaming LLM 240 tok/s** (60 Frames × 4 tok × 20 Subs) | **`38.0 µs`** (`Sint.frameBatch`, 1,200 disp.) | `140.0 µs` (`ValueNotifier`, 4,800 disp.)<br/>`142.0 µs` (Riverpod) · `181.0 µs` (BLoC) | **4× menos dispatches a UI**<br/>**3.68×** vs `ValueNotifier` · **4.76×** vs BLoC |
| **AOT Nativo — Transacción CRUD** (2,000 × 4 campos, 20 Widgets) | **`164.0 µs`** (`Sint.batch` + `Computed`, 0 alloc) | `199.0 µs` (Riverpod `select`)<br/>`911.0 µs` (BLoC) · `2,060 µs` (`ValueNotifier`) | **12.56×** vs `ValueNotifier` sin batch<br/>**5.55×** vs BLoC · **1.21×** vs Riverpod `select` |
| **AOT Nativo — 10,000 Nodos Activos (RSS)** | **`+0 KiB`** (`Rx` sin `Stream`) | `+512 KiB` (`ValueNotifier`)<br/>`+1,568 KiB` (Riverpod) · `+2,688 KiB` (BLoC) | **Sin sobrecarga de `StreamController` por señal** |
| **Pilar N** — 1,000 Rutas con Prefijo Compartido (`/api/item999/:id`) | **`2.56 µs/op`** (Trie Multinivel) | `250.48 µs/op` (Escaneo regex lineal) | **97.8× más rápido** (escalado constante $O(\text{depth})$) |
| **Ciclo Completo S·I·N·T** | **`3.57 µs/op`** | — | **~280,000 ciclos completos/seg** |

---

## Migración desde GetX en 60 Segundos

```bash
# Vista previa segura sin modificar archivos:
dart run sint:migrate . --dry-run

# Aplicar migración de pubspec.yaml y símbolos Get* -> Sint*:
dart run sint:migrate . --apply

# Linter arquitectónico de solo lectura en CI (12 reglas):
dart run sint:audit . --fail-on-warnings --strict --json
```

> **Compatibilidad sin breaking changes en `2.x`**: Todos los alias `@Deprecated` (`Get`, `GetxController`, `GetMaterialApp`, `GetPage`, `GetBuilder`, `GetRouterOutlet`) permanecen operativos durante todo `2.x` antes de `3.0.0`.

---

## Documentación y Recursos

- **Guías por Pilar**: [Estado](state_management.md) · [Inyección](injection_management.md) · [Navegación](navigation_management.md) · [Traducción](translation_management.md)
- **Referencia para Asistentes IA**: [llms.txt](../../llms.txt)
- **Migración Material / Cupertino Standalone**: [MIGRATION_DESIGN_SYSTEMS.md](../../MIGRATION_DESIGN_SYSTEMS.md)
- **Guía de Migración para Grandes Apps GetX**: [docs/MIGRATING_LARGE_GETX_APPS.md](../../docs/MIGRATING_LARGE_GETX_APPS.md)
- **Benchmarks y Metodología**: [test/benchmarks/README.md](../../test/benchmarks/README.md) · [performance/README.md](../../performance/README.md)
- **Historial y Roadmap**: [CHANGELOG.md](../../CHANGELOG.md) · [ROADMAP.md](../../ROADMAP.md)
