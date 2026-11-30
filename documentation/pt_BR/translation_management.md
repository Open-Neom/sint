# Gerenciamento de Traduções (Pilar T)

- [Configuração](#configuração)
- [Definindo Traduções](#definindo-traduções)
- [`.tr` Reativo, Parâmetros e Plurais](#tr-reativo-parâmetros-e-plurais)
- [Pacotes de Idioma Lazy e Troca Sem Reassemble](#pacotes-de-idioma-lazy-e-troca-sem-reassemble)
- [Telemetria de Chaves Ausentes e Tradução de Endpoints](#telemetria-de-chaves-ausentes-e-tradução-de-endpoints)
- [Inspeção em Tempo de Execução (`Sint.diagnostics`)](#inspeção-em-tempo-de-execução-sintdiagnostics)

---

O pilar **Translation** do SINT oferece buscas em dicionários pré-resolvidos em `O(1)`, interpolação `.trParams` em passagem única, reatividade nativa do `.tr` dentro de `Obx` / `ObxSelect` / `Computed`, carregamento lazy por idioma e troca de locale sem chamar `performReassemble()`.

---

## Configuração

Configure as traduções diretamente em `SintApp` (ou `SintMaterialApp` / `SintCupertinoApp`):

```dart
SintApp(
  materialTheme: ThemeData(),
  translations: AppTranslations(),
  locale: Sint.deviceLocale ?? const Locale('pt', 'BR'),
  fallbackLocale: const Locale('en', 'US'),
  initialRoute: '/',
  sintPages: [...],
)
```

---

## Definindo Traduções

```dart
class AppTranslations extends Translations {
  @override
  Map<String, Map<String, String>> get keys => {
    'pt_BR': {
      'hello': 'Olá Mundo',
      'logged_in': 'Conectado como @name',
      'item_count_zero': 'Nenhum item',
      'item_count': '1 item',
      'item_count_plural': '@count itens',
    },
    'en_US': {
      'hello': 'Hello World',
      'logged_in': 'Logged in as @name',
      'item_count_zero': 'No items',
      'item_count': '1 item',
      'item_count_plural': '@count items',
    },
  };
}
```

---

## `.tr` Reativo, Parâmetros e Plurais

`.tr` registra automaticamente uma leitura leve de sinal sempre que avaliado dentro de `Obx`, `ObxSelect` ou `Sint.computed`:

```dart
// Tradução reativa simples
Obx(() => Text('hello'.tr))

// Substituição de parâmetros em passagem única
Obx(() => Text('logged_in'.trParams({'name': controller.userName.value})))

// Tratamento automático de _zero / singular / _other
Obx(() => Text(
  'item_count'.trPluralParams(
    'item_count_plural',
    controller.count.value,
    {'count': '${controller.count.value}'},
  ),
))
```

---

## Pacotes de Idioma Lazy e Troca Sem Reassemble

Adie o carregamento de dicionários JSON/ARB grandes até que o usuário selecione o idioma. Chamadas concorrentes para o mesmo locale compartilham um único `Future` em andamento:

```dart
Sint.registerLazyTranslations('pt_BR', () async {
  return await loadPortugueseDictionary();
});

// Carrega sob demanda (se necessário) e atualiza todos os widgets Obx/.tr ativos em O(1)
// SEM chamar WidgetsBinding.performReassemble():
await Sint.updateLocale(const Locale('pt', 'BR'));
```

Também é possível mesclar dicionários de pacotes modulares incrementalmente em runtime usando `Sint.appendTranslations({...})` (clona mapas `const` com segurança).

---

## Telemetria de Chaves Ausentes e Tradução de Endpoints

```dart
// Reporte chaves ausentes em CI ou analytics:
Sint.onMissingTranslationKey = (key, locale) {
  Sint.log('Chave de tradução ausente "$key" para $locale');
};
```

Defina `translateEndpoints: true` no `SintApp` para localizar automaticamente segmentos de URL de rotas via `PathTranslator`.

---

## Inspeção em Tempo de Execução (`Sint.diagnostics`)

```dart
final i18n = Sint.diagnostics.localizationSnapshot();
// { locale, fallbackLocale, loadedLocales, lazyLoaderLocales, dictionarySizes }
```
