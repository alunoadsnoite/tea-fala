import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tea_fala/core/language/translation_service.dart';
import 'package:tea_fala/core/language/language_service.dart';
import 'package:tea_fala/core/theme/theme_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('TranslationService', () {
    test('deve retornar tradução em português', () {
      final language = LanguageService.instance;
      final tr = TranslationService(language);
      expect(tr.t('appTitle'), 'TEA Fala');
      expect(tr.t('home'), 'Início');
      expect(tr.t('settings'), 'Configurações');
    });

    test('deve retornar chave quando tradução não existe', () {
      final language = LanguageService.instance;
      final tr = TranslationService(language);
      expect(tr.t('chave_inexistente'), 'chave_inexistente');
    });

    test('deve suportar três idiomas', () {
      expect(AppLanguage.values.length, 3);
      expect(AppLanguage.values.contains(AppLanguage.pt), isTrue);
      expect(AppLanguage.values.contains(AppLanguage.en), isTrue);
      expect(AppLanguage.values.contains(AppLanguage.es), isTrue);
    });
  });

  group('ThemeService', () {
    test('deve inicializar com modo sistema por padrão', () async {
      final theme = ThemeService.instance;
      await theme.init();
      expect(theme.mode, AppThemeMode.system);
    });

    test('deve alterar o modo de tema', () async {
      final theme = ThemeService.instance;
      await theme.init();
      await theme.setMode(AppThemeMode.dark);
      expect(theme.mode, AppThemeMode.dark);
      expect(theme.flutterThemeMode, ThemeMode.dark);

      await theme.setMode(AppThemeMode.light);
      expect(theme.mode, AppThemeMode.light);
      expect(theme.flutterThemeMode, ThemeMode.light);

      await theme.setMode(AppThemeMode.system);
      expect(theme.mode, AppThemeMode.system);
      expect(theme.flutterThemeMode, ThemeMode.system);
    });
  });

  group('LanguageService', () {
    test('deve inicializar com português por padrão', () async {
      final language = LanguageService.instance;
      await language.init();
      expect(language.language, AppLanguage.pt);
      expect(language.language.name, 'Português');
      expect(language.language.code, 'pt');
    });

    test('deve alterar o idioma', () async {
      final language = LanguageService.instance;
      await language.init();
      await language.setLanguage(AppLanguage.en);
      expect(language.language, AppLanguage.en);
      expect(language.language.name, 'English');
      expect(language.language.code, 'en');

      await language.setLanguage(AppLanguage.es);
      expect(language.language, AppLanguage.es);
      expect(language.language.name, 'Español');
      expect(language.language.code, 'es');
    });

    test('deve retornar locale correto para cada idioma', () async {
      final language = LanguageService.instance;
      await language.init();

      await language.setLanguage(AppLanguage.pt);
      expect(language.language.locale, const Locale('pt', 'BR'));

      await language.setLanguage(AppLanguage.en);
      expect(language.language.locale, const Locale('en', 'US'));

      await language.setLanguage(AppLanguage.es);
      expect(language.language.locale, const Locale('es', 'ES'));
    });
  });
}
