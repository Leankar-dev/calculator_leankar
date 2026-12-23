import 'package:calculator_05122025/domain/enums/theme_preference.dart';
import 'package:calculator_05122025/domain/repositories/settings_repository.dart';
import 'package:calculator_05122025/presentation/settings/settings_state.dart';
import 'package:calculator_05122025/presentation/shared/constants/app_languages.dart';
import 'package:material_ui/material_ui.dart';

class SettingsViewModel extends ChangeNotifier {
  SettingsViewModel({required this._repository});

  static const Locale defaultLocale = AppLanguages.defaultLocale;

  static final List<Locale> supportedLocales = AppLanguages.locales;

  final SettingsRepository _repository;

  SettingsState _state = const SettingsState();

  SettingsState get state => _state;
  ThemeMode get themeMode => _state.themeMode;
  Locale get locale => _state.locale;

  Future<void> loadSettings({Locale deviceLocale = defaultLocale}) async {
    _state = _state.copyWith(themeMode: await _loadThemeMode());
    _state = _state.copyWith(
      locale:
          _parseLocale(await _repository.loadLocaleCode()) ??
          _matchDeviceLocale(deviceLocale),
    );
    notifyListeners();
  }

  Future<ThemeMode> _loadThemeMode() async {
    final storedPreference = await _repository.loadThemePreference();
    if (storedPreference != null) return _toThemeMode(storedPreference);

    await _repository.saveThemePreference(ThemePreference.light);
    return ThemeMode.light;
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (themeMode == mode) return;
    _state = _state.copyWith(themeMode: mode);
    notifyListeners();
    await _repository.saveThemePreference(_toPreference(mode));
  }

  Future<void> setLocale(Locale newLocale) async {
    if (locale == newLocale) return;
    _state = _state.copyWith(locale: newLocale);
    notifyListeners();
    await _repository.saveLocaleCode(_serializeLocale(newLocale));
  }

  ThemeMode _toThemeMode(ThemePreference preference) => switch (preference) {
    ThemePreference.light => ThemeMode.light,
    ThemePreference.dark => ThemeMode.dark,
    ThemePreference.system => ThemeMode.system,
  };

  ThemePreference _toPreference(ThemeMode mode) => switch (mode) {
    ThemeMode.light => ThemePreference.light,
    ThemeMode.dark => ThemePreference.dark,
    ThemeMode.system => ThemePreference.system,
  };

  Locale? _parseLocale(String? value) {
    if (value == null) return null;
    return supportedLocales.firstWhere(
      (locale) => _serializeLocale(locale) == value,
      orElse: () => defaultLocale,
    );
  }

  Locale _matchDeviceLocale(Locale deviceLocale) {
    return supportedLocales.firstWhere(
      (locale) => locale.languageCode == deviceLocale.languageCode,
      orElse: () => defaultLocale,
    );
  }

  String _serializeLocale(Locale locale) {
    if (locale.countryCode != null) {
      return '${locale.languageCode}_${locale.countryCode}';
    }
    return locale.languageCode;
  }
}
