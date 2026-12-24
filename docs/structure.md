# Estrutura do Projeto - Calculator Leankar

Aplicativo de calculadora Flutter com design neumórfico. Segue Clean Architecture + MVVM com `ChangeNotifier`, sem framework de DI.

As versões do app e dos pacotes estão no `pubspec.yaml`. Este documento descreve responsabilidades e fluxos, e não repete números que mudam a cada versão.

## Pastas

| Caminho | Conteúdo |
|---|---|
| `lib/main.dart` | Ponto de entrada; só chama `bootstrap()` |
| `lib/app/` | Inicialização (`bootstrap.dart`), criação das dependências (`app_composition.dart`), acesso a elas (`app_scope.dart`) e widget raiz (`app_calculator.dart`) |
| `lib/domain/` | Dart puro: entidades, enums, motor de cálculo, edição da expressão, `Result<T>` e os contratos de `repositories/` e `gateways/` |
| `lib/data/` | Implementações dos contratos: `repositories/` (SharedPreferences), `gateways/` (área de transferência e Unity LevelPlay), `codecs/` (JSON do histórico) e `logging/` |
| `lib/presentation/` | Uma pasta por funcionalidade (`calculator/`, `scientific/`, `imc/`, `settings/`, `splash/`, `consent/`) com ViewModel, estado, página e widgets |
| `lib/presentation/shared/` | O que mais de uma tela usa: tema, cores, medidas, textos traduzidos, teclado físico, formatação e widgets comuns |
| `lib/utils/` | Constantes de texto e a chave de anúncios vinda do `.env` |
| `lib/l10n/` | Fontes `.arb` e código gerado por `flutter gen-l10n` |
| `test/` | Espelha `lib/`; `mocks/` tem mocks manuais e `helpers/`, utilitários de teste |
| `tool/` | Verificadores usados no CI: regras do projeto e cobertura mínima |
| `assets/` | Logos e ícone da splash |
| `android/`, `ios/`, `web/` | Configuração de cada plataforma |

## Camadas

```
presentation ──▶ domain ◀── data
      ▲                      ▲
      └──────── app ─────────┘
```

| Camada | Pode importar |
|---|---|
| `domain` | Só `domain` e `utils/constants`; nenhum pacote, nem Flutter |
| `data` | `domain`, `utils` e pacotes |
| `presentation` | `domain`, `utils/constants`, `l10n`, `app/app_scope.dart` e pacotes; nunca `data` |
| `utils` | Só `utils` e pacotes |
| `app` | Tudo: é o único lugar que liga contratos a implementações |

`tool/check_project_rules.dart` acusa importações fora dessa tabela, e o CI falha se houver alguma.

- A página lê o estado do ViewModel com `ListenableBuilder` e chama métodos dele.
- O ViewModel recebe pelo construtor os contratos do domínio, sem valor padrão nem singleton. Os testes passam mocks por esse mesmo caminho.
- `AppComposition.create()` monta as dependências uma única vez. As páginas as obtêm com `AppScope.of(context)`.
- Configurações e consentimento têm um único ViewModel para o app todo. Os ViewModels de cada tela nascem e morrem com ela.

## Fluxos

### Inicialização

1. `bootstrap()` segura a splash nativa, cria as dependências e registra os tratadores globais de erro.
2. Carrega tema, idioma e consentimento salvos. Se falhar, registra o erro e usa os padrões.
3. Abre o app na `SplashPage`, que remove a splash nativa no primeiro quadro e depois vai para a `CalculatorPage`.

`OrientationScopeWidget` mantém celulares em retrato e libera a rotação em telas grandes.

### Cálculo na calculadora básica

1. O botão ou a tecla física chama um método do `CalculatorViewModel`.
2. O ViewModel valida, calcula e gera um novo `CalculatorState`.
3. O resultado entra no histórico, que é salvo pelo `HistoryRepository`. O histórico guarda no máximo 50 itens.
4. A tela é reconstruída pelo `ListenableBuilder`.

### Cálculo na científica

```
expressão → ExpressionTokenizerService → ShuntingYardService → RpnEvaluatorService → resultado
```

O `ExpressionEvaluatorService` coordena as etapas. As funções trigonométricas ficam no `TrigonometryService`. O `ExpressionEditor` cuida da digitação e devolve sempre um novo `ExpressionDraft`. O histórico da científica é separado do histórico da básica: cada `HistoryRepository` é criado com a própria chave.

### Anúncios e consentimento (só Android)

1. A `CalculatorPage` chama `AdConsentViewModel.initialize()`.
2. Sem escolha salva, o app mostra o próprio diálogo de consentimento (não usa Google UMP), que informa quais dados a Unity coleta e abre a política de privacidade. O mesmo link fica em Configurações.
3. Se a pessoa aceita, o SDK Unity LevelPlay é inicializado e o banner aparece. Se recusa, o SDK não é inicializado.
4. Se a inicialização falha, o banner não aparece, e o app tenta de novo quando volta ao primeiro plano.

A escolha pode ser alterada nas configurações.

### Logs

O domínio e a apresentação conhecem só o contrato `AppLogger`. O `LoggerService`, que o implementa, entrega os registros a um `LogSink`: `DeveloperLogSink` em debug e profile, `SystemLogSink` em release.

## Convenções

- **Nomes:** `*_page.dart`, `*_widget.dart`, `*_view_model.dart`, `*_state.dart`, `*_repository.dart`, `*_gateway.dart`, `*_service.dart` e `*_extension.dart`.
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
