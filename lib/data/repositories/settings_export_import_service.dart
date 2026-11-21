import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import 'package:tea_fala/core/language/language_service.dart';
import 'package:tea_fala/core/theme/app_state_notifier.dart';
import 'package:tea_fala/core/theme/theme_service.dart';

/// Modelo de configurações para exportação/importação.
class AppSettingsExport {
  final String appName;
  final String version;
  final String exportedAt;
  final AppThemeMode themeMode;
  final AppLanguage language;
  final bool imagesOnly;

  const AppSettingsExport({
    required this.appName,
    required this.version,
    required this.exportedAt,
    required this.themeMode,
    required this.language,
    required this.imagesOnly,
  });

  Map<String, dynamic> toMap() {
    return {
      'appName': appName,
      'version': version,
      'exportedAt': exportedAt,
      'themeMode': themeMode.index,
      'language': language.code,
      'imagesOnly': imagesOnly,
    };
  }

  String toJson() => jsonEncode(toMap());

  factory AppSettingsExport.fromMap(Map<String, dynamic> map) {
    return AppSettingsExport(
      appName: map['appName'] as String? ?? 'TEA Fala',
      version: map['version'] as String? ?? '1.0.0',
      exportedAt: map['exportedAt'] as String? ?? '',
      themeMode:
          AppThemeMode.values[(map['themeMode'] as int? ?? 0).clamp(
            0,
            AppThemeMode.values.length - 1,
          )],
      language: AppLanguage.values.firstWhere(
        (e) => e.code == (map['language'] as String? ?? 'pt'),
        orElse: () => AppLanguage.pt,
      ),
      imagesOnly: map['imagesOnly'] as bool? ?? false,
    );
  }

  factory AppSettingsExport.fromJson(String json) {
    return AppSettingsExport.fromMap(jsonDecode(json) as Map<String, dynamic>);
  }
}

/// Serviço para exportar e importar configurações do app.
class SettingsExportImportService {
  SettingsExportImportService._();
  static final SettingsExportImportService instance =
      SettingsExportImportService._();

  /// Exporta as configurações atuais como arquivo JSON e compartilha via share_plus.
  Future<bool> exportSettings({
    required ThemeService theme,
    required LanguageService language,
    required AppStateNotifier appState,
    required String appVersion,
  }) async {
    try {
      final export = AppSettingsExport(
        appName: 'TEA Fala',
        version: appVersion,
        exportedAt: DateTime.now().toIso8601String(),
        themeMode: theme.mode,
        language: language.language,
        imagesOnly: appState.imagesOnly,
      );

      final json = export.toJson();
      final fileName =
          'tea_fala_config_${DateTime.now().millisecondsSinceEpoch}.json';

      final dir = await getApplicationDocumentsDirectory();
      final file = File('${dir.path}/$fileName');
      await file.writeAsString(json);

      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path, name: fileName)],
          text:
              'Configurações do TEA Fala exportadas em ${DateTime.now().toString()}',
        ),
      );
      return true;
    } catch (e) {
      debugPrint('Erro ao exportar configurações: $e');
      return false;
    }
  }

  /// Importa configurações de uma string JSON.
  Future<Map<String, dynamic>?> importSettings(String json) async {
    try {
      final export = AppSettingsExport.fromJson(json);
      return {
        'themeMode': export.themeMode,
        'language': export.language,
        'imagesOnly': export.imagesOnly,
        'exportedAt': export.exportedAt,
        'appName': export.appName,
        'appVersion': export.version,
      };
    } catch (e) {
      debugPrint('Erro ao importar configurações: $e');
      return null;
    }
  }

  /// Aplica as configurações importadas.
  Future<void> applySettings({
    required Map<String, dynamic> settings,
    required ThemeService theme,
    required LanguageService language,
    required AppStateNotifier appState,
  }) async {
    try {
      final themeMode = settings['themeMode'] as AppThemeMode;
      final lang = settings['language'] as AppLanguage;
      final imagesOnly = settings['imagesOnly'] as bool;

      await theme.setMode(themeMode);
      await language.setLanguage(lang);
      await appState.setImagesOnly(imagesOnly);
    } catch (e) {
      debugPrint('Erro ao aplicar configurações: $e');
    }
  }
}
