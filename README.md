# Calculadora Neumórfica / Neumorphic Calculator / Calculadora Neumórfica

<p align="center">
  <img src="assets/images/logo.png" alt="Logo" width="100">
</p>

---

## Idiomas / Languages / Idiomas

- [Português (BR)](#português-br)
- [English](#english)
- [Español](#español)

---

# Português (BR)

## Calculadora Neumórfica

Uma calculadora Flutter com design neumórfico moderno, desenvolvida seguindo as melhores práticas de arquitetura e testes.

### Funcionalidades

- Operações aritméticas básicas: adição, subtração, multiplicação e divisão
- Cálculo de porcentagem e troca de sinal (±)
- Suporte a entrada via teclado físico
- Design neumórfico elegante
- Tema claro, escuro ou do sistema
- Separador decimal com vírgula (padrão brasileiro)
- Tratamento de erro para divisão por zero
- Histórico de cálculos com persistência local
- Copiar/colar resultados (Ctrl+C / Ctrl+V)
- Formatação automática de números grandes
- Calculadora científica (trigonometria em graus/radianos, logaritmos, raiz, potência, fatorial, parênteses e memória)
- Calculadora de IMC com classificação, peso ideal e aviso de uso
- Layout para celular e tablet, com rotação liberada em telas grandes
- Tela de configurações (tema e idioma)
- Suporte a 5 idiomas: inglês, espanhol, francês, italiano e português (Brasil)
- Splash animada "Teclas em Órbita" (toque para pular e respeito ao modo de movimento reduzido)
- Anúncios banner via Unity LevelPlay, exclusivos da versão Android, com diálogo de consentimento próprio (sem AdMob/UMP)

### Capturas de Tela

A calculadora apresenta um design neumórfico com botões em alto-relevo e display em baixo-relevo, proporcionando uma experiência visual moderna e agradável.

### Atalhos de Teclado

| Tecla | Ação |
|-------|------|
| `0-9` | Inserir números |
| `+`, `-`, `*`, `/` | Operações |
| `,` ou `.` | Separador decimal |
| `Enter` ou `=` | Calcular resultado |
| `Backspace` | Apagar último dígito |
| `Escape` ou `Delete` | Limpar tudo |
| `%` | Calcular porcentagem |
| `C` | Limpar display |
| `Ctrl+C` | Copiar resultado |
| `Ctrl+V` | Colar número |

Na calculadora científica, `C` não limpa. As teclas próprias dela são:

| Tecla | Ação |
|-------|------|
| `S`, `C`, `T` | sen, cos, tan |
| `L`, `N` | log, ln |
| `P` | π |
| `(`, `)` | Parênteses |
| `!` | Fatorial |
| `^` | Potência |

### Como Executar

```bash
# Clonar o repositório
git clone <url-do-repositorio>

# Entrar no diretório
cd calculator_leankar

# Instalar dependências
flutter pub get

# Criar o .env a partir de .env.example e preencher UNITY_APP_KEY_ANDROID
cp .env.example .env

# Gerar o código do envied (chave do Unity App)
dart run build_runner build --delete-conflicting-outputs

# Executar o app
flutter run

# Executar testes
flutter test

# Analisar código
flutter analyze
```

### Gerar Versão de Release (Android)

Exige `android/key.properties` com os dados da chave de assinatura. Sem ele, o build de release falha de propósito.

```bash
flutter build appbundle
```

### Tecnologias

- **Flutter** 3.50.4 / **Dart** 3.14.4
- [gusto_neumorphic](https://pub.dev/packages/gusto_neumorphic) - Design neumórfico
- [shared_preferences](https://pub.dev/packages/shared_preferences) - Persistência local
- [intl](https://pub.dev/packages/intl) - Formatação de números e suporte a i18n
- [package_info_plus](https://pub.dev/packages/package_info_plus) - Informações de versão do app
- [unity_levelplay_mediation](https://pub.dev/packages/unity_levelplay_mediation) - Anúncios banner via Unity LevelPlay (Android)
- [envied](https://pub.dev/packages/envied) + `build_runner` - Chave do Unity App carregada de forma ofuscada a partir de `.env`
- [flutter_native_splash](https://pub.dev/packages/flutter_native_splash) - Splash screen nativa
- `flutter_localizations` - Internacionalização (5 idiomas)

### Arquitetura

O app segue um padrão de controllers (`ChangeNotifier`) + páginas + widgets, com dependências injetadas via construtor (fallback para singleton `.instance`), sem framework de DI:

| Pasta em `lib/` | Conteúdo |
|---|---|
| `app/` | Inicialização, widget raiz e temas |
| `controllers/` | Lógica das telas, com estado imutável |
| `data/` | Codificação e carregamento do histórico |
| `models/` | Modelos imutáveis |
| `pages/` | Telas: splash, calculadora, científica, IMC e configurações |
| `services/` | Cálculo de expressões, armazenamento, logs e anúncios |
| `widgets/` | Componentes, separados por tela |
| `utils/` | Constantes, enums, extensões, mixins e formatação |
| `l10n/` | Traduções (`.arb`) e código gerado |

Mais detalhes em [docs/structure.md](docs/structure.md).

### Testes

A pasta `test/` espelha `lib/`, com mocks manuais injetados via construtor. O CI roda formatação, regras do projeto, análise estática e testes, e exige pelo menos 90% de cobertura de linhas. Para repetir localmente:

```bash
dart format --output=none --set-exit-if-changed lib test tool
dart run tool/check_project_rules.dart
flutter analyze
flutter test --coverage
dart run tool/check_coverage.dart 90
```

### Padrões de Código

- Todos os widgets são implementados como classes (`StatelessWidget` ou `StatefulWidget`)
- Gerenciamento de estado com `ChangeNotifier` e estado imutável (`copyWith`)
- Separação de responsabilidades entre UI e lógica
- Nomenclatura consistente e em inglês
- Testes automatizados para todas as funcionalidades, com mocks injetados via construtor

---

# English

## Neumorphic Calculator

A Flutter calculator with modern neumorphic design, developed following best practices for architecture and testing.

### Features

- Basic arithmetic operations: addition, subtraction, multiplication, and division
- Percentage calculation and sign toggle (±)
- Physical keyboard input support
- Elegant neumorphic design
- Light, dark or system theme
- Comma as decimal separator (Brazilian standard)
- Error handling for division by zero
- Calculation history with local persistence
- Copy/paste results (Ctrl+C / Ctrl+V)
- Automatic formatting for large numbers
- Scientific calculator (trigonometry in degrees/radians, logarithms, square root, power, factorial, parentheses and memory)
- BMI calculator with classification, ideal weight and usage notice
- Phone and tablet layouts, with rotation enabled on large screens
- Settings screen (theme and language)
- Support for 5 languages: English, Spanish, French, Italian, and Portuguese (Brazil)
- Animated "Orbiting Keys" splash screen (tap to skip, honors reduced motion)
- Banner ads via Unity LevelPlay, Android only, with a custom in-app consent dialog (no AdMob/UMP)

### Screenshots

The calculator features a neumorphic design with embossed buttons and engraved display, providing a modern and pleasant visual experience.

### Keyboard Shortcuts

| Key | Action |
|-----|--------|
| `0-9` | Insert numbers |
| `+`, `-`, `*`, `/` | Operations |
| `,` or `.` | Decimal separator |
| `Enter` or `=` | Calculate result |
| `Backspace` | Delete last digit |
| `Escape` or `Delete` | Clear all |
| `%` | Calculate percentage |
| `C` | Clear display |
| `Ctrl+C` | Copy result |
| `Ctrl+V` | Paste number |

In the scientific calculator, `C` does not clear. Its own keys are:

| Key | Action |
|-----|--------|
| `S`, `C`, `T` | sin, cos, tan |
| `L`, `N` | log, ln |
| `P` | π |
| `(`, `)` | Parentheses |
| `!` | Factorial |
| `^` | Power |

### How to Run

```bash
# Clone the repository
git clone <repository-url>

# Enter the directory
cd calculator_leankar

# Install dependencies
flutter pub get

# Create .env from .env.example and fill in UNITY_APP_KEY_ANDROID
cp .env.example .env

# Generate envied code (Unity App key)
dart run build_runner build --delete-conflicting-outputs

# Run the app
flutter run

# Run tests
flutter test

# Analyze code
flutter analyze
```

### Release Build (Android)

Requires `android/key.properties` with the signing key data. Without it, the release build fails on purpose.

```bash
flutter build appbundle
```

### Technologies

- **Flutter** 3.50.4 / **Dart** 3.14.4
- [gusto_neumorphic](https://pub.dev/packages/gusto_neumorphic) - Neumorphic design
- [shared_preferences](https://pub.dev/packages/shared_preferences) - Local persistence
- [intl](https://pub.dev/packages/intl) - Number formatting and i18n support
- [package_info_plus](https://pub.dev/packages/package_info_plus) - App version info
- [unity_levelplay_mediation](https://pub.dev/packages/unity_levelplay_mediation) - Banner ads via Unity LevelPlay (Android)
- [envied](https://pub.dev/packages/envied) + `build_runner` - Unity App key loaded obfuscated from `.env`
- [flutter_native_splash](https://pub.dev/packages/flutter_native_splash) - Native splash screen
- `flutter_localizations` - Internationalization (5 languages)

### Architecture

The app follows a controller (`ChangeNotifier`) + pages + widgets pattern, with dependencies injected via constructor (falling back to a `.instance` singleton) and no DI framework:

| Folder in `lib/` | Contents |
|---|---|
| `app/` | Startup, root widget and themes |
| `controllers/` | Screen logic, with immutable state |
| `data/` | History encoding and loading |
| `models/` | Immutable models |
| `pages/` | Screens: splash, calculator, scientific, BMI and settings |
| `services/` | Expression evaluation, storage, logs and ads |
| `widgets/` | Components, grouped by screen |
| `utils/` | Constants, enums, extensions, mixins and formatting |
| `l10n/` | Translations (`.arb`) and generated code |

More details in [docs/structure.md](docs/structure.md) (in Portuguese).

### Tests

The `test/` folder mirrors `lib/`, with hand-written mocks injected via constructor. CI runs formatting, project rules, static analysis and tests, and requires at least 90% line coverage. To repeat it locally:

```bash
dart format --output=none --set-exit-if-changed lib test tool
dart run tool/check_project_rules.dart
flutter analyze
flutter test --coverage
dart run tool/check_coverage.dart 90
```

### Code Standards

- All widgets are implemented as classes (`StatelessWidget` or `StatefulWidget`)
- State management with `ChangeNotifier` and immutable state (`copyWith`)
- Separation of concerns between UI and logic
- Consistent naming conventions in English
- Automated tests for all features, with mocks injected via constructor

---

# Español

## Calculadora Neumórfica

Una calculadora Flutter con diseño neumórfico moderno, desarrollada siguiendo las mejores prácticas de arquitectura y pruebas.

### Funcionalidades

- Operaciones aritméticas básicas: suma, resta, multiplicación y división
- Cálculo de porcentaje y cambio de signo (±)
- Soporte para entrada por teclado físico
- Diseño neumórfico elegante
- Tema claro, oscuro o del sistema
- Coma como separador decimal (estándar brasileño)
- Manejo de errores para división por cero
- Historial de cálculos con persistencia local
- Copiar/pegar resultados (Ctrl+C / Ctrl+V)
- Formato automático para números grandes
- Calculadora científica (trigonometría en grados/radianes, logaritmos, raíz, potencia, factorial, paréntesis y memoria)
- Calculadora de IMC con clasificación, peso ideal y aviso de uso
- Diseño para móvil y tableta, con rotación habilitada en pantallas grandes
- Pantalla de configuración (tema e idioma)
- Soporte para 5 idiomas: inglés, español, francés, italiano y portugués (Brasil)
- Splash animada "Teclas en Órbita" (toque para saltar y respeta el movimiento reducido)
- Anuncios banner mediante Unity LevelPlay, exclusivos de la versión Android, con un diálogo de consentimiento propio (sin AdMob/UMP)

### Capturas de Pantalla

La calculadora presenta un diseño neumórfico con botones en relieve y pantalla hundida, proporcionando una experiencia visual moderna y agradable.

### Atajos de Teclado

| Tecla | Acción |
|-------|--------|
| `0-9` | Insertar números |
| `+`, `-`, `*`, `/` | Operaciones |
| `,` o `.` | Separador decimal |
| `Enter` o `=` | Calcular resultado |
| `Backspace` | Borrar último dígito |
| `Escape` o `Delete` | Limpiar todo |
| `%` | Calcular porcentaje |
| `C` | Limpiar pantalla |
| `Ctrl+C` | Copiar resultado |
| `Ctrl+V` | Pegar número |

En la calculadora científica, `C` no limpia. Sus teclas propias son:

| Tecla | Acción |
|-------|--------|
| `S`, `C`, `T` | sen, cos, tan |
| `L`, `N` | log, ln |
| `P` | π |
| `(`, `)` | Paréntesis |
| `!` | Factorial |
| `^` | Potencia |

### Cómo Ejecutar

```bash
# Clonar el repositorio
git clone <url-del-repositorio>

# Entrar en el directorio
cd calculator_leankar

# Instalar dependencias
flutter pub get

# Crear el .env a partir de .env.example y completar UNITY_APP_KEY_ANDROID
cp .env.example .env

# Generar el código de envied (clave del Unity App)
dart run build_runner build --delete-conflicting-outputs

# Ejecutar la app
flutter run

# Ejecutar pruebas
flutter test

# Analizar código
flutter analyze
```

### Generar la Versión de Release (Android)

Requiere `android/key.properties` con los datos de la clave de firma. Sin él, el build de release falla a propósito.

```bash
flutter build appbundle
```

### Tecnologías

- **Flutter** 3.50.4 / **Dart** 3.14.4
- [gusto_neumorphic](https://pub.dev/packages/gusto_neumorphic) - Diseño neumórfico
- [shared_preferences](https://pub.dev/packages/shared_preferences) - Persistencia local
- [intl](https://pub.dev/packages/intl) - Formato de números y soporte de i18n
- [package_info_plus](https://pub.dev/packages/package_info_plus) - Información de versión de la app
- [unity_levelplay_mediation](https://pub.dev/packages/unity_levelplay_mediation) - Anuncios banner mediante Unity LevelPlay (Android)
- [envied](https://pub.dev/packages/envied) + `build_runner` - Clave del Unity App cargada de forma ofuscada desde `.env`
- [flutter_native_splash](https://pub.dev/packages/flutter_native_splash) - Splash screen nativa
- `flutter_localizations` - Internacionalización (5 idiomas)

### Arquitectura

La app sigue un patrón de controllers (`ChangeNotifier`) + páginas + widgets, con dependencias inyectadas vía constructor (con fallback a singleton `.instance`), sin framework de DI:

| Carpeta en `lib/` | Contenido |
|---|---|
| `app/` | Inicialización, widget raíz y temas |
| `controllers/` | Lógica de las pantallas, con estado inmutable |
| `data/` | Codificación y carga del historial |
| `models/` | Modelos inmutables |
| `pages/` | Pantallas: splash, calculadora, científica, IMC y configuración |
| `services/` | Cálculo de expresiones, almacenamiento, logs y anuncios |
| `widgets/` | Componentes, separados por pantalla |
| `utils/` | Constantes, enums, extensiones, mixins y formato |
| `l10n/` | Traducciones (`.arb`) y código generado |

Más detalles en [docs/structure.md](docs/structure.md) (en portugués).

### Pruebas

La carpeta `test/` refleja `lib/`, con mocks manuales inyectados vía constructor. El CI ejecuta formato, reglas del proyecto, análisis estático y pruebas, y exige al menos un 90% de cobertura de líneas. Para repetirlo localmente:

```bash
dart format --output=none --set-exit-if-changed lib test tool
dart run tool/check_project_rules.dart
flutter analyze
flutter test --coverage
dart run tool/check_coverage.dart 90
```

### Estándares de Código

- Todos los widgets están implementados como clases (`StatelessWidget` o `StatefulWidget`)
- Gestión de estado con `ChangeNotifier` y estado inmutable (`copyWith`)
- Separación de responsabilidades entre UI y lógica
- Nomenclatura consistente en inglés
- Pruebas automatizadas para todas las funcionalidades, con mocks inyectados vía constructor

---

## Autor / Author / Autor

<p align="center">
  <strong>Leankar.dev</strong><br>
  📧 leankar.dev@gmail.com<br>
  🌐 <a href="https://leankar.dev">https://leankar.dev</a>
</p>

---

## Licença / License / Licencia

Este projeto está sob a [licença MIT](LICENSE). / This project is under the [MIT license](LICENSE). / Este proyecto está bajo la [licencia MIT](LICENSE).
