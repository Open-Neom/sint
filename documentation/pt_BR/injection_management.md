# Gerenciamento de Injeção (Pilar I)

- [DI Orientada a Contratos (`Bind.contract` e `Sint.contract`)](#di-orientada-a-contratos-bindcontract-e-sintcontract)
- [Bindings Declarativos de Rota e Raiz (`Binds` / `MultiBinder`)](#bindings-declarativos-de-rota-e-raiz-binds--multibinder)
- [Registro Imperativo (`put`, `lazyPut`, `putAsync`, `create`)](#registro-imperativo-put-lazyput-putasync-create)
- [Serviços Permanentes com Workers Reativos (`SintService`)](#serviços-permanentes-com-workers-reativos-sintservice)
- [Sobrescritas em Escopo e Testes (`SintScope`)](#sobrescritas-em-escopo-e-testes-sintscope)
- [Recuperação e Substituição de Instâncias](#recuperação-e-substituição-de-instâncias)
- [SmartManagement e Ciclo de Vida](#smartmanagement-e-ciclo-de-vida)
- [Inspeção em Tempo de Execução (`Sint.diagnostics`)](#inspeção-em-tempo-de-execução-sintdiagnostics)

---

O pilar **Injection** do SINT é um contêiner de dependências indexado por `Type` reificado (100% seguro sob minificação Web/Wasm) com buscas `O(1)` (~47M buscas/s), detecção de dependências circulares e descarte determinístico `O(M)` vinculado à rota.

---

## DI Orientada a Contratos (`Bind.contract` e `Sint.contract`)

Em Clean Architecture, interfaces de domínio (`AuthService`) ficam desacopladas das implementações concretas (`AuthController extends SintController implements AuthService`). Registre ambos em uma única fábrica compartilhada com uma linha:

```dart
// Declarativo (em SintApp / SintPage / Binds):
Bind.contract<AuthService, AuthController>(
  () => AuthController(),
  aliases: [SessionManageable], // Interfaces adicionais opcionais
  fenix: true,
)

// Imperativo / Imediato:
Sint.contract<AuthService, AuthController>(() => AuthController(), fenix: true);
Sint.putContract<AuthService, AuthController>(AuthController());
await Sint.putContractAsync<AuthService, AuthController>(() async => AuthController());
```

Tanto `Sint.find<AuthService>()` quanto `Sint.find<AuthController>()` retornam exatamente a mesma instância e compartilham um único ciclo de vida.

> **Múltiplas implementações**: Registre várias implementações com `tag` de `S` e recupere todas com `Sint.findAll<S>()` ou `Sint.findAt<S>(index)`.

---

## Bindings Declarativos de Rota e Raiz (`Binds` / `MultiBinder`)

`Binds` achata qualquer quantidade de bindings declarativos em **1 único `MultiBindElement` (`InheritedModel<Type>`)** — eliminando árvores profundamente aninhadas de `InheritedWidget` (profundidade de widget `O(1)`):

```dart
SintApp(
  materialTheme: ThemeData(),
  initialRoute: '/',
  binds: [
    Bind.put<LoggerService>(LoggerService()), // SintService => permanent por padrão
    Bind.contract<AuthService, AuthController>(() => AuthController(), fenix: true),
  ],
  sintPages: [
    SintPage(
      name: '/profile',
      binds: [
        Bind.lazyPut<ProfileController>(() => ProfileController()),
      ],
      page: () => const ProfileView(),
    ),
  ],
)
```

> **Importante**: `Bind.put` recebe uma **instância** (`Bind.put(MyController())`), nunca uma closure fábrica (`Bind.put(() => MyController())`). Use `Bind.lazyPut(() => MyController())` para fábricas lazy.

---

## Registro Imperativo (`put`, `lazyPut`, `putAsync`, `create`)

```dart
// Singleton imediato
Sint.put<AuthController>(AuthController());
Sint.put<ApiService>(ApiService(), permanent: true);
Sint.put<ItemController>(ItemController(), tag: 'unique-tag');

// Singleton lazy (instanciado no primeiro Sint.find)
Sint.lazyPut<ApiService>(() => ApiService(), fenix: true);

// Singleton assíncrono
await Sint.putAsync<LocalStore>(() async => LocalStore.open());

// Nova instância a cada chamada de Sint.find
Sint.create<RowController>(() => RowController());
```

---

## Serviços Permanentes com Workers Reativos (`SintService`)

Subclasses de `SintService` são `permanent: true` por padrão e sobrevivem às transições de rota até serem removidas com `Sint.delete<MyService>(force: true)` ou `Sint.reset()`.

A partir do **SINT 2.4.0**, `SintService` inclui `SintWorkersMixin`, oferecendo os mesmos workers síncronos zero-`Stream` e helpers reativos do `SintController` com limpeza automática em `onClose()`:

```dart
class SessionService extends SintService {
  final authToken = ''.obs;
  late final isAuthenticated = computed(() => authToken.value.isNotEmpty);

  @override
  void onInit() {
    super.onInit();
    ever<String>(authToken, (token) => persistToken(token));
    debounce<String>(authToken, (_) => syncProfile(), duration: const Duration(milliseconds: 300));
  }
}
```

---

## Sobrescritas em Escopo e Testes (`SintScope`)

Sobrescreva dependências em uma subárvore de widgets ou em testes unitários sem mutar o registro global do SINT. Todo `SintController` / `SintService` criado dentro de um escopo recebe `onClose()` automaticamente ao sair:

```dart
// Teste unitário headless:
await SintScope.run(
  overrides: [
    SintOverride.contract<AuthService, FakeAuthController>(
      () => FakeAuthController(),
    ),
  ],
  body: () async {
    expect(Sint.find<AuthService>().isLoggedIn, isTrue);
  },
);

// Subárvore de widgets (suporta múltiplos escopos irmãos lado a lado):
SintScope(
  overrides: [
    SintOverride.value<AuthService>(FakeAuthService()),
  ],
  child: const LoginPage(),
)
```

---

## Recuperação e Substituição de Instâncias

```dart
final auth = Sint.find<AuthService>();
final optional = Sint.findOrNull<AnalyticsService>();
final ctrl = Sint.findOrPut<SessionController>(() => SessionController());
final plugins = Sint.findAll<AudioPlugin>();

// Substituir um binding existente de forma limpa:
Sint.replace<AuthService>(CustomAuthService());

// Remoção manual (normalmente gerenciada automaticamente no pop da rota):
Sint.delete<AuthController>();
```

Dependências circulares (ex.: `A` depende de `B`, que depende de `A`) falham imediatamente com um `StateError` descritivo exibindo o ciclo exato de resolução.

---

## SmartManagement e Ciclo de Vida

| Modo | Comportamento |
| --- | --- |
| `SmartManagement.full` (padrão) | Descarta automaticamente controladores não permanentes da rota no pop (`O(M)`). |
| `SmartManagement.onlyBuilder` | Descarta apenas instâncias criadas por bindings de rota ou `lazyPut`. |
| `SmartManagement.keepFactory` | Descarta instâncias no pop preservando as fábricas lazy para recriação automática. |

---

## Inspeção em Tempo de Execução (`Sint.diagnostics`)

```dart
final diSnapshot = Sint.diagnostics.dependenciesSnapshot();
// Reporta count, activeScopes e flags type/tag/permanent/fenix/initialized/instantiated.
```
