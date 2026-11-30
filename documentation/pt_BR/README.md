# SINT

<p align="center">
  <img src="https://raw.githubusercontent.com/Open-Neom/sint/main/assets/SINT%20-%20Logo%20-%202026.png" alt="SINT Framework" width="240"/>
</p>

<p align="center">
  <strong>State · Injection · Navigation · Translation</strong><br/>
  Micro-framework de desempenho extremo e Clean Architecture para Flutter — validado em produção em DAWs de áudio em tempo real, motores 3D/VR, streams EEG de 256 Hz e inferência LLM no dispositivo.
</p>

<p align="center">
  <a href="https://pub.dev/packages/sint"><img src="https://img.shields.io/pub/v/sint.svg?label=sint&color=blue" alt="pub package"/></a>
  <a href="../../LICENSE"><img src="https://img.shields.io/badge/license-MIT-green.svg" alt="License: MIT"/></a>
  <a href="https://github.com/sponsors/Open-Neom"><img src="https://img.shields.io/badge/Sponsor-GitHub%20Sponsors-ea4aaa?logo=githubsponsors" alt="GitHub Sponsors"/></a>
</p>

<div align="center">

[![English](https://img.shields.io/badge/English-blueviolet?style=flat-square)](../../README.md)
[![Español](https://img.shields.io/badge/Español-blueviolet?style=flat-square)](../es_ES/README.md)
[![Português](https://img.shields.io/badge/Português-blueviolet?style=flat-square)](#)

</div>

---

## Os Quatro Pilares

O SINT concentra-se estritamente em quatro pilares fundamentais — sem clientes HTTP, validadores nem bloat desnecessário:

| Pilar | APIs Principais | Guia |
| --- | --- | --- |
| **S — State** | `SintController`, `Obx`, `ObxSelect`, `.obs`, `Sint.computed`, `Sint.batch`, `Sint.frameBatch`, `FrameThrottledRx`, `RxFuture`, `SintStatus`, `SintView` | [Documentação de Estado](state_management.md) |
| **I — Injection** | `Bind.contract`, `Bind.putContract`, `Sint.put`, `Sint.lazyPut`, `Sint.find`, `Sint.findOrPut`, `Sint.findAll`, `SintScope`, `SintService` | [Documentação de Injeção](injection_management.md) |
| **N — Navigation** | `SintApp`, `SintPage`, `SintRoute`, `SintRouterOutlet`, `globalMiddlewares`, `limitedSwipe`, `Sint.toNamed`, `Sint.maybePop`, `Sint.canPop`, `Sint.pop`, `pathParams`, `queryParams` | [Documentação de Navegação](navigation_management.md) |
| **T — Translation** | `.tr`, `.trParams`, `Translations`, `Sint.updateLocale`, `Sint.registerLazyTranslations`, `translateEndpoints` | [Documentação de Tradução](translation_management.md) |

---

## Validado no Limite em Plataformas de Alto Desempenho ([Open Neom](https://github.com/Open-Neom))

A maioria das bibliotecas de estado em Flutter foi projetada pensando apenas em formulários CRUD. **O SINT é desenvolvido e validado em produção em mais de `70` pacotes modulares de Clean Architecture do Open Neom**, impulsionando aplicações que levam o orçamento de frames do Flutter ao limite:

| Carga de Produção | Plataformas Open Neom | Como o SINT Mantém 60–120 FPS |
| --- | --- | --- |
| **Audio DAW, VST e DSP em Tempo Real** | `neom_daw`, `neom_vst`, `neom_generator`, [Cyberneom](https://cyberneom-edd2d.web.app) | `Sint.frameBatch` e `FrameThrottledRx` agrupam playheads, medidores VU e automação DSP em **1 único flush por VSync** sem alocações na heap. |
| **Cenas 3D / VR e Flutter GPU** | `vrlizate`, `vrlizate_scene`, `neom_vr` | `Obx` e `ObxSelect` isolam HUDs de poses de câmera/controles de alta frequência enquanto `SintScope` isola múltiplos viewports. |
| **EEG em Tempo Real e Biofeedback** | `neom_eeg`, `cyberneom` | Rajadas multicanal de 256 Hz são agrupadas na taxa de atualização da tela (**8× menos dispatches na UI**) sem alocar `StreamController` ou `Timer`. |
| **Edge AI no Dispositivo e Streaming LLM** | [Itzli](https://itzli-app.web.app), `saia_edge`, `saia_gguf` | Streams de 50–100+ tokens/s atualizam buffers de chat sem jank via `Sint.frameBatch`, enquanto `Bind.contract` alterna backends locais e em nuvem. |
| **Ecossistemas Modulares e Web/Wasm** | `neom_craft_workspace`, [EMXI](https://emxi-9c5b5.web.app), [Gigmeout](https://gig-me-out.web.app) | `MultiBinder` em um único `Element` ($O(1)$ de profundidade), DI por `Type` reificado (100% seguro contra minificação Web/Wasm) e roteador Prefix Trie multinível. |

---

## Novidades no SINT 2.4.0

1. **Gesto de Voltar no iOS Limitado à Borda por Padrão (`limitedSwipe: true`) e `SintApp.customTransition` Global**:
   - No iOS, o gesto interativo de retorno agora usa a borda inicial por padrão (`limitedSwipe: true`), preservando a convivência nativa com `PageView` horizontal e carrosséis sem interceptar arrastos no meio da tela. O gesto em tela cheia continua disponível como opt-in explícito em `SintApp(limitedSwipe: false)` ou por rota em `SintPage(limitedSwipe: false)`.
   - `SintApp(customTransition: ...)` agora é aplicado diretamente quando nenhuma `defaultTransition` explícita é informada.
2. **Workers Reativos Sem `Stream` no `SintService` (`SintWorkersMixin`)**:
   - `SintService` agora compartilha o mesmo mixin síncrono zero-`Stream` do `SintController`: `ever`, `everAll`, `everSync`, `once`, `debounce`, `interval`, `computed`, `frameThrottled`, `rxFuture` e `autoDispose`, com limpeza automática em `onClose()` e zero alocações extras quando não utilizados.
3. **CLIs `dart run sint:migrate` e `dart run sint:audit` Expandidos (12 Regras Reais)**:
   - Além de reescrever `pubspec.yaml` e símbolos `Get*` → `Sint*`, o migrador agora converte `SnackPosition.BOTTOM` / `SnackPosition.TOP` → `SnackPosition.bottom` / `SnackPosition.top` e `GetSingleTickerProviderStateMixin` / `GetTickerProviderStateMixin` → mixins nativos do Flutter (fora de comentários e strings).
   - Novas regras de auditoria: `sint_no_get_platform` (orientando para `kIsWeb` / `defaultTargetPlatform`) e `pubspec_intl_version` (alertando sobre pins `intl <0.20` incompatíveis com `material_ui ^1.11.1`).
4. **Primitivas Reativas de Alta Frequência (`Sint.frameBatch`, `FrameThrottledRx`, `ObxSelect`) e Diagnósticos (`Sint.diagnostics`)**:
   - Coalescência alinhada a VSync para streams de 256 Hz e tokens de LLM, `ObxSelect<T>` inline, `Sint.findOrPut<T>()`, `Sint.argumentsAs<T>()`, e extensões VM Service (`ext.sint.*`) para inspeção ao vivo em modo debug/profile.
5. **Guia para Grandes Bases GetX e Matriz de Benchmarks AOT**:
   - Guia completo para migração incremental de apps GetX grandes em [`docs/MIGRATING_LARGE_GETX_APPS.md`](../../docs/MIGRATING_LARGE_GETX_APPS.md) e benchmarks AOT reproduzíveis (`dart compile exe`) comparando SINT, `ValueNotifier`, Riverpod e BLoC em [`test/benchmarks/README.md`](../../test/benchmarks/README.md).

---

## Início Rápido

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

  // Sinal derivado limitado ao VSync (auto-disposed ao fechar a rota)
  late final uiSample = frameThrottled(sampleHz);
  late final label = computed(() => '${channel.value}: ${uiSample.value} Hz');

  /// Chamado a 256 Hz a partir de um callback nativo DSP/EEG/WebSocket:
  void onHardwarePacket(int hz) => Sint.frameBatch(() {
    sampleHz.value = hz; // Agrupado em 1 único flush de UI por frame VSync!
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

### Regras de Ouro em 30 Segundos

| Cenário | Idioma Recomendado no SINT 2.4 | Por quê |
| --- | --- | --- |
| **Fechar dialog / bottom sheet** | `Sint.pop(result)` | Fecha apenas o overlay ativo sem remover acidentalmente a rota de página abaixo. |
| **Voltar de uma rota de página** | `Sint.back(result: value)` ou `Sint.maybePop(value)` | Respeita `PopScope` e lida com segurança com a rota raiz. |
| **Registrar contrato + controller** | `Bind.contract<AuthService, AuthController>(() => AuthController(), fenix: true)` | Fábrica compartilhada em uma linha; elimina pontes manuais de 2 linhas. |
| **Atualização síncrona multi-campo** | `Sint.batch(() { a.value = 1; b.value = 2; })` | Recalcula `Computed` e reconstrói `Obx` 1 vez em vez de $N$ vezes. |
| **Stream de alta frequência (60–1000 Hz)** | `Sint.frameBatch(...)` ou `controller.frameThrottled(rx)` | Limita notificações de UI ao VSync da tela com zero alocações de `Stream`/`Timer`. |
| **Fatia de um `Rx<Model>` complexo** | `ObxSelect(selector: () => m.value.field, builder: ...)` | Reconstrói somente quando o campo selecionado realmente muda. |

---

## Migrando do GetX em 60 Segundos

Use os CLIs integrados em Dart puro para visualizar, migrar e auditar sua base de código:

```bash
# 1. Pré-visualizar todas as mudanças e alertas arquiteturais sem alterar arquivos:
dart run sint:migrate . --dry-run

# 2. Aplicar reescrita de pubspec.yaml e símbolos Dart (Get* -> Sint*, SnackPosition, TickerProvider):
dart run sint:migrate . --apply

# 3. Executar auditoria arquitetural somente leitura no CI (12 regras, sai com 1 em WARN):
dart run sint:audit . --fail-on-warnings --strict

# 4. Exportar diagnóstico JSON para pipelines CI:
dart run sint:audit . --json
```

> **Compatibilidade sem breaking changes na linha `2.x`**: Todos os aliases `@Deprecated` `Get*` (`Get`, `GetxController`, `GetMaterialApp`, `GetPage`, `GetBuilder`, `GetRouterOutlet`) permanecem funcionais durante toda a série `2.x` para permitir migrações incrementais antes da `3.0.0`.

---

## Diagnóstico em Tempo de Execução (`Sint.diagnostics`)

```dart
// 1. Perfilar hot-spots de rebuilds em Obx / ObxSelect:
Sint.diagnostics.enableRebuildTracking = true;
print(Sint.diagnostics.rebuildStats());

// 2. Capturar um snapshot unificado JSON dos 4 pilares:
final snapshot = Sint.diagnostics.snapshot();
```

Em builds debug e profile (`!kReleaseMode`), o `SintRoot` registra automaticamente cinco extensões VM Service (`ext.sint.getSnapshot`, `ext.sint.getDependencies`, `ext.sint.getRoutes`, `ext.sint.getLocalization`, `ext.sint.getRebuildStats`).

---

## Documentação e Recursos

- **Guias dos Pilares**: [Estado](state_management.md) · [Injeção](injection_management.md) · [Navegação](navigation_management.md) · [Tradução](translation_management.md)
- **Referência para Assistentes de IA**: [llms.txt](../../llms.txt)
- **Migração para Material / Cupertino Standalone**: [MIGRATION_DESIGN_SYSTEMS.md](../../MIGRATION_DESIGN_SYSTEMS.md)
- **Guia de Migração para Grandes Apps GetX**: [docs/MIGRATING_LARGE_GETX_APPS.md](../../docs/MIGRATING_LARGE_GETX_APPS.md)
- **Benchmarks e Metodologia**: [test/benchmarks/README.md](../../test/benchmarks/README.md) · [performance/README.md](../../performance/README.md)
- **Histórico e Roadmap**: [CHANGELOG.md](../../CHANGELOG.md) · [ROADMAP.md](../../ROADMAP.md)
