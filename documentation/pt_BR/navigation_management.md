# Gerenciamento de Navegação (Pilar N)

- [Configuração do Host da Aplicação (`SintApp`)](#configuração-do-host-da-aplicação-sintapp)
- [Navegação Nomeada e Tipada (`SintRoute`)](#navegação-nomeada-e-tipada-sintroute)
- [Fechando Páginas vs. Overlays (`Sint.back` vs `Sint.pop` vs `Sint.maybePop`)](#fechando-páginas-vs-overlays-sintback-vs-sintpop-vs-sintmaybepop)
- [Templates Estendidos de Rota e Precedência](#templates-estendidos-de-rota-e-precedência)
- [Middlewares (`SintMiddleware` e `globalMiddlewares`)](#middlewares-sintmiddleware-e-globalmiddlewares)
- [Overlays Sem Context (`SnackBar`, `Dialog`, `BottomSheet`)](#overlays-sem-context-snackbar-dialog-bottomsheet)
- [Navegação Aninhada (`SintRouterOutlet`)](#navegação-aninhada-sintrouteroutlet)
- [Gestos de Voltar no iOS, Transições e Inspeção em Runtime](#gestos-de-voltar-no-ios-transições-e-inspeção-em-runtime)

---

O pilar **Navigation** do SINT combina um roteador **Multi-Level Prefix Trie** (casamento `O(depth)` — **97.8× mais rápido** em 1.000 rotas com prefixo compartilhado), descarte determinístico de DI vinculado à rota, middlewares Navigator 2.0 e overlays context-free com fallback automático para testes com `MaterialApp` / `CupertinoApp`.

---

## Configuração do Host da Aplicação (`SintApp`)

`SintApp` é o host moderno standalone para Flutter 3.47+ (`material_ui` e `cupertino_ui`). `SintMaterialApp` e `SintCupertinoApp` seguem totalmente suportados durante toda a série `2.x`.

```dart
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sint/sint.dart';

void main() => runApp(
  SintApp(
    materialTheme: ThemeData(),
    initialRoute: '/',
    globalMiddlewares: [AuthGuard()],
    sintPages: [
      SintPage(name: '/', page: () => const HomePage()),
      SintPage(
        name: '/profile/:userId',
        page: () => const ProfilePage(),
        transition: Transition.cupertino,
      ),
    ],
    unknownRoute: SintPage(name: '/404', page: () => const NotFoundPage()),
  ),
);
```

> Prefira sempre `initialRoute:` + `sintPages:` em vez do parâmetro depreciado `home:` ou do legado `getPages:`.

---

## Navegação Nomeada e Tipada (`SintRoute`)

### Navegação por String

```dart
Sint.toNamed('/details');
Sint.toNamed('/profile/:userId', pathParams: {'userId': '42'}, queryParams: {'tab': 'posts'});
Sint.offNamed('/home');
Sint.offAndToNamed('/checkout');
Sint.offAllNamed('/login');

// Push anônimo (passe sempre uma closure `() => Widget` para ciclo de vida e transições):
final result = await Sint.to(() => const PaymentScreen());
Sint.off(() => const ReceiptScreen());
```

Leia parâmetros de forma limpa e separada:

```dart
Sint.pathParams['userId'];       // '42' (apenas segmentos de path; sempre tem precedência)
Sint.queryParams['tab'];         // 'posts' (apenas query string)
Sint.argumentsAs<ProfileArgs>(); // Leitura tipada segura (retorna null em mismatch ou testes headless)
```

### Rotas Tipadas em Tempo de Compilação (`SintRoute<TArgs, TResult>`)

```dart
const profileRoute = SintRoute<ProfileArgs, bool>('/profile/:id');

// Registro em sintPages:
profileRoute.page(
  binds: [Bind.lazyPut(() => ProfileController())],
  page: () => const ProfilePage(),
);

// Navegação com argumentos e retorno verificados pelo compilador:
final saved = await profileRoute.to(
  arguments: const ProfileArgs(tab: 1),
  pathParams: {'id': '42'},
  queryParams: {'ref': 'feed'},
);
```

---

## Fechando Páginas vs. Overlays (`Sint.back` vs `Sint.pop` vs `Sint.maybePop`)

Nunca chame `Navigator.of(context).*` diretamente em um app SINT:

| Ação | API | Observações |
| --- | --- | --- |
| **Fechar um Dialog ou BottomSheet** | `Sint.pop(result)` | Fecha com segurança o overlay no topo sem remover a rota de página abaixo (protegido por `canPop`). |
| **Voltar de uma rota de página** | `Sint.back(result: value)` | Remove a rota de página atual e descarta automaticamente seus controladores vinculados. |
| **Respeitar `PopScope` / pop seguro na raiz** | `await Sint.maybePop(result)` | Fecha overlays ativos primeiro, respeita `PopScope(canPop: false)` e retorna `false` com segurança na rota raiz. |
| **Verificar se é possível voltar** | `Sint.canPop` / `Sint.canBack` | Verificação context-free antes de exibir botões de voltar customizados. |

---

## Templates Estendidos de Rota e Precedência

```dart
SintPage(name: '/user/:id', page: () => const UserPage()),          // parâmetro obrigatório
SintPage(name: '/user/:id?', page: () => const UserPage()),         // parâmetro opcional
SintPage(name: '/user/:id(\\d+)', page: () => const UserPage()),    // parâmetro com regex
SintPage(name: '/docs/:slug*', page: () => const DocsPage()),       // 0+ segmentos restantes
SintPage(name: '/files/:path+', page: () => const FilesPage()),     // 1+ segmentos restantes
```

Ordem de precedência: **literal > parâmetro regex > parâmetro simples > wildcard**.

---

## Middlewares (`SintMiddleware` e `globalMiddlewares`)

Sobrescreva `redirect` (síncrono) ou `redirectDelegate` (assíncrono). Os guards são aplicados de forma consistente antes de mutações da pilha em `toNamed`, `offNamed`, `offNamedUntil`, `offAndToNamed`, `offAllNamed`, `off` e `offAll`:

```dart
class AuthGuard extends SintMiddleware {
  @override
  RouteSettings? redirect(String? route) {
    final auth = Sint.find<AuthService>();
    if (!auth.isLoggedIn && route != '/login') {
      return const RouteSettings(name: '/login');
    }
    return null;
  }
}
```

Anexe globalmente via `SintApp(globalMiddlewares: [AuthGuard()])` ou por página via `SintPage(middlewares: [...])`.

---

## Overlays Sem Context (`SnackBar`, `Dialog`, `BottomSheet`)

```dart
Sint.snackbar(
  'Salvo',
  'Faixa exportada com sucesso',
  snackPosition: SnackPosition.bottom,
  duration: const Duration(seconds: 3),
);

final confirmed = await Sint.dialog<bool>(
  AlertDialog(
    title: const Text('Confirmar'),
    actions: [
      TextButton(onPressed: () => Sint.pop(false), child: const Text('Cancelar')),
      TextButton(onPressed: () => Sint.pop(true), child: const Text('Confirmar')),
    ],
  ),
);

await Sint.bottomSheet(const MixerSheet());
```

Todas as APIs de overlay também fazem fallback automático para um `NavigatorState` montado em `MaterialApp` / `CupertinoApp` ao testar widgets modulares isoladamente.

---

## Navegação Aninhada (`SintRouterOutlet`)

```dart
SintRouterOutlet(
  anchorRoute: '/dashboard',
  initialRoute: '/dashboard/overview',
)
```

Use `IndexedRouteBuilder` para pilhas de abas persistentes sincronizadas com chamadas imperativas `Sint.toNamed`.

---

## Gestos de Voltar no iOS, Transições e Inspeção em Runtime

- **Gesto de voltar limitado à borda no iOS por padrão (SINT 2.4.0)**: `limitedSwipe` tem padrão `true` (alinhado ao comportamento nativo Cupertino/iOS), garantindo que arrastos horizontais dentro de `PageView`, `TabBarView` ou carrosséis nunca sejam interceptados pelo pop da rota. Para ativar o gesto em tela cheia, configure `SintApp(limitedSwipe: false)` globalmente ou `SintPage(limitedSwipe: false)` em páginas específicas. Você também pode ajustar a largura da área ativa na borda com `gestureWidth`.
- **Transições `const` e `customTransition` global**: Todas as 11 transições nativas (`Transition.fade`, `Transition.fadeIn`, `Transition.cupertino`, `Transition.rightToLeft`, `Transition.downToUp`, `Transition.zoom`, etc.) são `const` com zero alocações de `Tween` por frame e respeitam `materialTheme.pageTransitionsTheme`. Ao definir `SintApp(customTransition: MeuCustomTransition())` sem especificar `defaultTransition`, sua transição customizada é aplicada automaticamente em todo o app.

Inspecione a pilha de navegação ao vivo em runtime via:

```dart
final nav = Sint.diagnostics.routesSnapshot();
// { treeInitialized, currentRoute, previousRoute, canBack, canPop, activePages, ... }
```
