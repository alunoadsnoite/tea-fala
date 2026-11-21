import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:tea_fala/core/theme/app_theme.dart';
import 'package:tea_fala/core/theme/app_state_notifier.dart';
import 'package:tea_fala/core/theme/theme_service.dart';
import 'package:tea_fala/core/theme/tts_service.dart';
import 'package:tea_fala/core/theme/audio_record_service.dart';
import 'package:tea_fala/core/language/language_service.dart';
import 'package:tea_fala/core/language/translation_service.dart';
import 'package:tea_fala/presentation/screens/home_screen.dart';
import 'package:tea_fala/presentation/screens/settings_screen.dart';
import 'package:tea_fala/presentation/screens/splash_screen.dart';
import 'package:tea_fala/presentation/screens/emergency_screen.dart';

void main() {
  // Captura erros não tratados para não travar silenciosamente.
  FlutterError.onError = (details) {
    debugPrint('ERRO FLUTTER: ${details.exception}');
    debugPrint('Stack: ${details.stack}');
  };

  runApp(const TeaFalaApp());
}

class TeaFalaApp extends StatefulWidget {
  const TeaFalaApp({super.key});

  @override
  State<TeaFalaApp> createState() => _TeaFalaAppState();
}

class _TeaFalaAppState extends State<TeaFalaApp> {
  // Serviços singleton (inicialização lazy e defensiva)
  final ThemeService _theme = ThemeService.instance;
  final LanguageService _language = LanguageService.instance;
  final TtsService _tts = TtsService.instance;
  final AudioRecordService _audioRecord = AudioRecordService.instance;
  final AppStateNotifier _appState = AppStateNotifier.instance;

  TranslationService? _tr;
  bool _pronto = false;

  @override
  void initState() {
    super.initState();
    _inicializar();
  }

  Future<void> _inicializar() async {
    // Inicialização mínima e segura - nunca trava a abertura do app.
    await _theme.init();
    await _language.init();
    await _appState.init();
    // TTS e áudio são inicializados lazy (sob demanda)
    if (mounted) {
      setState(() {
        _tr = TranslationService(_language);
        _pronto = true;
      });
      await _tts.init();
      await _tts.setLanguage(_ttsCodeFor(_language.language));
    }
  }

  /// Mapeia o idioma do app para o código do TTS.
  String _ttsCodeFor(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.pt:
        return 'pt-BR';
      case AppLanguage.en:
        return 'en-US';
      case AppLanguage.es:
        return 'es-ES';
    }
  }

  /// Callback para mudança de idioma
  void _onLanguageChanged(AppLanguage lang) async {
    if (mounted) {
      setState(() {});
      await _tts.setLanguage(_ttsCodeFor(lang));
    }
  }

  /// Callback para mudança de tema
  void _onThemeChanged(AppThemeMode mode) async {
    if (mounted) {
      setState(() {});
      await _theme.setMode(mode);
    }
  }

  @override
  void dispose() {
    _tts.dispose();
    _audioRecord.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Mostra splash screen enquanto inicializa
    if (!_pronto) {
      return const MaterialApp(
        key: ValueKey('splash'),
        debugShowCheckedModeBanner: false,
        home: SplashScreen(),
      );
    }

    final tr = _tr ?? TranslationService(_language);

    return MaterialApp(
      title: tr.t('appTitle'),
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme(),
      darkTheme: AppTheme.darkTheme(),
      themeMode: _theme.flutterThemeMode,
      supportedLocales: const [
        Locale('pt', 'BR'),
        Locale('en', 'US'),
        Locale('es', 'ES'),
      ],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      locale: _language.language.locale,
      home: HomeScreen(
        tts: _tts,
        audioRecord: _audioRecord,
        appState: _appState,
        tr: tr,
      ),
      routes: {
        '/settings': (_) => SettingsScreen(
          theme: _theme,
          language: _language,
          appState: _appState,
          tr: tr,
          audioRecord: _audioRecord,
          onLanguageChanged: _onLanguageChanged,
          onThemeChanged: _onThemeChanged,
        ),
        '/emergency': (_) => EmergencyScreen(tts: _tts, tr: tr),
      },
    );
  }
}
