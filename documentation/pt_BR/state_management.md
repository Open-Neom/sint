# Gerenciamento de Estado (Pilar S)

- [Sinais Reativos (`.obs`, `Obx`, `ObxSelect`)](#sinais-reativos-obs-obx-obxselect)
- [Estado Derivado (`Sint.computed`) e Agrupamento Síncrono (`Sint.batch`)](#estado-derivado-sintcomputed-e-agrupamento-síncrono-sintbatch)
- [UI de Alta Frequência em Tempo Real (`Sint.frameBatch` e `FrameThrottledRx`)](#ui-de-alta-frequência-em-tempo-real-sintframebatch-e-framethrottledrx)
- [Estado Assíncrono (`RxFuture<T>` e `SintStatus<T>`)](#estado-assíncrono-rxfuturet-e-sintstatust)
- [Workers Síncronos Sem `Stream` (`SintController` e `SintService`)](#workers-síncronos-sem-stream-sintcontroller-e-sintservice)
- [Gerenciador de Estado Simples (`SintBuilder`)](#gerenciador-de-estado-simples-sintbuilder)
- [Perfilamento de Rebuilds em Runtime (`Sint.diagnostics`)](#perfilamento-de-rebuilds-em-runtime-sintdiagnostics)
- [Notas de Desempenho](#notas-de-desempenho)

---

O pilar **State** do SINT é um motor de sinais síncronos zero-`Stream`, projetado tanto para UI cotidiana quanto para cargas extremas em Flutter (DAWs de áudio em tempo real, HUDs 3D/VR, streams EEG de 256 Hz e streaming de tokens LLM no dispositivo).

---

## Sinais Reativos (`.obs`, `Obx`, `ObxSelect`)

Torne qualquer valor observável com `.obs`:

```dart
final count = 0.obs;
final name = 'SINT'.obs;
final items = <String>[].obs;
final user = User(name: 'Serzen', age: 30).obs;
```

### `Obx` (Caminho Rápido Single-Slot com Zero Alocações)

```dart
Obx(
  () => Text('${controller.count.value}'),
  debugLabel: 'counter-label', // Rótulo opcional para Sint.diagnostics
)
```

- `Obx` reconstrói apenas quando o valor observado muda de fato (`==`).
- Widgets `Obx` que observam um único sinal armazenam a assinatura inline sem alocar `Map`, `Set` ou `List`.
- Ramos condicionais `if`/`else` são podados automaticamente a cada build — zero vazamento de listeners obsoletos.
- Leia valores sem rastrear dependências usando `rx.peek` ou `Sint.untrack(() => ...)`.

### `ObxSelect<T>` (Seletor Fino Inline)

Observe apenas uma fatia de um `Rx<Model>` complexo sem precisar declarar campos `Computed` extras:

```dart
ObxSelect<double>(
  debugLabel: 'alpha-power',
  selector: () => controller.telemetry.value.alphaPower,
  equals: (prev, next) => (prev - next).abs() < 0.05, // Igualdade customizada opcional
  builder: (power) => Text('${power.toStringAsFixed(2)} µV'),
)
```

---

## Estado Derivado (`Sint.computed`) e Agrupamento Síncrono (`Sint.batch`)

```dart
class CartController extends SintController {
  final items = 1.obs;
  final price = 25.0.obs;
  final tax = 2.0.obs;

  // Propagação em diamante sem glitches; auto-disposed em onClose().
  // Passe `lazy: true` para adiar o cálculo enquanto não houver observadores.
  late final total = computed(() => (items.value * price.value) + tax.value);

  void applyBundle() => Sint.batch(() {
    items.value += 2;
    price.value = 20.0;
    tax.value = 1.5;
  }); // Recalcula `total` e notifica `Obx` UMA única vez em vez de 3.
}
```

---

## UI de Alta Frequência em Tempo Real (`Sint.frameBatch` e `FrameThrottledRx`)

Para fluxos mais rápidos que a taxa de atualização da tela (playheads de áudio de 60–1000 Hz, medidores VU, biossinais EEG, controles VR ou streams de LLM a 100 tok/s):

### 1. `Sint.frameBatch` (Coalescência Alinhada ao VSync)

```dart
/// Seguro para chamar a 256+ Hz a partir de callbacks FFI, DSP ou WebSocket:
void onHardwarePacket(double sample, double peakDb) {
  Sint.frameBatch(() {
    eegSample.value = sample;
    meterDb.value = peakDb;
  });
}
```

Múltiplas chamadas a `Sint.frameBatch` chegando em ticks assíncronos separados coalescem em `O(1)` em **no máximo um flush de UI logo antes do próximo frame VSync do Flutter**. Use `Sint.flushFrameBatch()` para forçar o flush imediato em testes ou hooks de encerramento.

### 2. `FrameThrottledRx<T>` (`rx.throttledToFrame()` / `controller.frameThrottled(rx)`)

```dart
class SynthController extends SintController {
  final rawPlayheadMs = 0.obs;

  // Limitado a 1 emissão por VSync; ignora notificações sem observadores ou
  // quando o jitter sub-frame retorna ao último valor emitido. Auto-disposed em onClose().
  late final uiPlayheadMs = frameThrottled(rawPlayheadMs);
}
```

- **Zero alocações de `StreamController` e zero `Timer`**.
- Funciona nativamente com `Obx`, `ObxSelect`, `Computed`, `ever` e `ValueListenableBuilder` do Flutter.

---

## Estado Assíncrono (`RxFuture<T>` e `SintStatus<T>`)

Use `rxFuture(...)` em `SintController` ou `SintService` para estado assíncrono *stale-while-revalidate* com pattern matching exaustivo do Dart 3:

```dart
class ProfileController extends SintController {
  late final profile = rxFuture(() => repo.fetchProfile());
}

Obx(() => switch (controller.profile.value) {
  LoadingStatus(:final previousData) when previousData != null =>
      ProfileBody(previousData, refreshing: true),
  LoadingStatus() => const CircularProgressIndicator(),
  SuccessStatus(:final data) => ProfileBody(data),
  EmptyStatus() => const Text('Perfil não encontrado'),
  ErrorStatus(:final error) => Text('Erro: $error'),
})
```

---

## Workers Síncronos Sem `Stream` (`SintController` e `SintService`)

Os workers executam diretamente em callbacks de `ListNotifier` (zero sobrecarga de `StreamController`) e são limpos automaticamente no `onClose()` tanto em `SintController` quanto em `SintService` (via `SintWorkersMixin` no SINT 2.4):

```dart
class SyncService extends SintService {
  final count = 0.obs;
  final items = 1.obs;
  final price = 25.0.obs;
  final query = ''.obs;
  final clicks = 0.obs;

  @override
  void onInit() {
    super.onInit();
    ever<int>(count, (v) => Sint.log('alterado: $v'));
    everAll([items, price], (_) => Sint.log('entradas alteradas'));
    once<int>(count, (v) => Sint.log('primeira alteração: $v'));
    debounce<String>(query, (q) => search(q), duration: const Duration(milliseconds: 300));
    interval<int>(clicks, (c) => track(c), duration: const Duration(seconds: 1));
  }
}
```

---

## Gerenciador de Estado Simples (`SintBuilder`)

Para reconstruções manuais granulares sem campos `.obs`:

```dart
class CounterController extends SintController {
  int counter = 0;
  void increment() {
    counter++;
    update(['counter-text']); // Grupos de ID dinâmicos vazios são podados ao desmontar
  }
}

SintBuilder<CounterController>(
  id: 'counter-text',
  init: CounterController(),
  builder: (c) => Text('${c.counter}'),
)
```

---

## Perfilamento de Rebuilds em Runtime (`Sint.diagnostics`)

Ative o rastreamento de hot-spots de rebuild em modo debug/profile (zero impacto em release):

```dart
Sint.diagnostics.enableRebuildTracking = true;
// Interaja com a tela...
print(Sint.diagnostics.rebuildStats()); // Ordenado de forma decrescente por contagem
```

---

## Notas de Desempenho

Consulte a metodologia completa e os resultados em Dart VM JIT e binário nativo AOT (`dart compile exe`) em [`test/benchmarks/README.md`](../../test/benchmarks/README.md):

| Carga de Trabalho | Mediana SINT 2.4 | Baseline | Ganho |
| --- | ---: | ---: | --- |
| 60 frames × 8 rajadas/frame (256–480 Hz) × 50 inscritos | **`20.6 µs`** (`Sint.frameBatch`) | `73.3 µs` (`ValueNotifier`) | **8× menos dispatches · 3.56× mais rápido** |
| Tela de 20 widgets, atualização de 4 campos + total derivado | **`0.23 µs/op`** (`Sint.batch` + `Computed`) | `0.90 µs/op` (`ChangeNotifier`) | **4.0× mais rápido** |
| Notificação pura de sinal (1 listener) | **`0.010 µs/op`** | — | Hot path sem alocações |
