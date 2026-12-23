# Estrutura do Projeto - Calculator Leankar

Aplicativo de calculadora Flutter com design neumórfico. Segue o padrão controllers (`ChangeNotifier`) + páginas + widgets, sem framework de DI.

As versões do app e dos pacotes estão no `pubspec.yaml`. Este documento descreve responsabilidades e fluxos, e não repete números que mudam a cada versão.

## Pastas

| Caminho | Conteúdo |
|---|---|
| `lib/main.dart` | Ponto de entrada; só chama `bootstrap()` |
| `lib/app/` | Inicialização (`bootstrap.dart`), widget raiz (`app_calculator.dart`) e temas (`app_theme.dart`) |
| `lib/controllers/` | Um controller por tela ou recurso, com estado imutável (`copyWith`) |
| `lib/data/history/` | Codificação do histórico em JSON e controle do carregamento |
| `lib/models/` | Modelos imutáveis: histórico, token de expressão, IMC, idioma, registro de log e medidas da splash |
| `lib/pages/` | Splash, calculadora, científica, IMC e configurações |
| `lib/services/` | Cálculo de expressões, validação de erros, armazenamento, logs e Unity LevelPlay |
| `lib/widgets/` | Componentes comuns na raiz; os demais em `ads/`, `imc/`, `scientific/`, `settings/` e `splash/` |
| `lib/utils/` | Constantes, enums, extensões, mixins, teclado físico, formatação, limites de entrada e `Result<T>` |
| `lib/l10n/` | Fontes `.arb` e código gerado por `flutter gen-l10n` |
| `test/` | Espelha `lib/`; `mocks/` tem mocks manuais e `helpers/`, utilitários de teste |
| `tool/` | Verificadores usados no CI: regras do projeto e cobertura mínima |
| `assets/` | Logos e ícone da splash |
| `android/`, `ios/`, `web/` | Configuração de cada plataforma |

## Camadas

```
Páginas e widgets ── callbacks ──▶ Controllers ──▶ Services / data / models
        ▲                              │
        └────── ListenableBuilder ◀────┘ notifyListeners()
```

- A UI só lê o estado do controller e chama métodos dele.
- As dependências entram pelo construtor, com valor padrão: `service ?? Service.instance`. Os testes passam mocks por esse mesmo caminho.

## Fluxos

### Inicialização

1. `bootstrap()` segura a splash nativa e registra os tratadores globais de erro.
2. Carrega tema, idioma e consentimento salvos. Se falhar, registra o erro e usa os padrões.
3. Abre o app na `SplashPage`, que remove a splash nativa no primeiro quadro e depois vai para a `CalculatorPage`.

`OrientationScopeWidget` mantém celulares em retrato e libera a rotação em telas grandes.

### Cálculo na calculadora básica

1. O botão ou a tecla física chama um método do `CalculatorController`.
2. O controller valida, calcula e gera um novo `CalculatorState`.
3. O resultado entra no histórico, que é salvo pelo `StorageService`. O histórico guarda no máximo 50 itens.
4. A tela é reconstruída pelo `ListenableBuilder`.

### Cálculo na científica

```
expressão → ExpressionTokenizerService → ShuntingYardService → RpnEvaluatorService → resultado
```

O `ExpressionEvaluatorService` coordena as etapas. As funções trigonométricas ficam no `TrigonometryService`. O histórico da científica é separado do histórico da básica.

### Anúncios e consentimento (só Android)

1. A `CalculatorPage` chama `AdConsentController.initialize()`.
2. Sem escolha salva, o app mostra o próprio diálogo de consentimento (não usa Google UMP).
3. Se a pessoa aceita, o SDK Unity LevelPlay é inicializado e o banner aparece. Se recusa, o SDK não é inicializado.
4. Se a inicialização falha, o banner não aparece, e o app tenta de novo quando volta ao primeiro plano.

A escolha pode ser alterada nas configurações.

### Logs

O `LoggerService` entrega os registros a um `LogSink`: `DeveloperLogSink` em debug e profile, `SystemLogSink` em release.

## Convenções

- **Nomes:** `*_page.dart`, `*_widget.dart`, `*_controller.dart`, `*_state.dart`, `*_service.dart` e `*_extension.dart`.
- **Widgets:** sempre classes; nunca funções que retornam `Widget`.
- **Código:** sem comentários e sem dot shorthand.
- **Cores de texto e ícones:** vêm de `ThemeColorsExtension`, porque mudam entre tema claro e escuro.
- **Números:** vírgula decimal, ponto de milhar e até 15 dígitos digitados.
- **Erros esperados:** `Result<T>` em vez de exceções.
- **Código gerado:** nunca editar `*.g.dart` nem `app_localizations*.dart`.

## Ambiente e build

- O `.env` (não versionado, modelo em `.env.example`) fornece `UNITY_APP_KEY_ANDROID`.
- `dart run build_runner build --delete-conflicting-outputs` gera `lib/utils/env/app_env.g.dart`. Repita sempre que o `.env` mudar.
- O build de release do Android exige `android/key.properties`.

## Qualidade

O CI (`.github/workflows/ci.yml`) roda, nesta ordem: formatação, regras do projeto, análise estática, testes com cobertura e cobertura mínima de 90%. O Dependabot propõe atualizações dos pacotes toda semana e das actions todo mês.
