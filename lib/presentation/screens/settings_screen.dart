import 'package:tea_fala/presentation/screens/custom_icons_screen.dart';

import 'package:flutter/material.dart';
import 'package:tea_fala/core/language/language_service.dart';
import 'package:tea_fala/core/language/translation_service.dart';
import 'package:tea_fala/core/theme/app_state_notifier.dart';
import 'package:tea_fala/core/theme/audio_record_service.dart';
import 'package:tea_fala/core/theme/theme_service.dart';
import 'package:tea_fala/data/repositories/contact_repository.dart';
import 'package:tea_fala/data/repositories/custom_audio_repository.dart';
import 'package:tea_fala/data/repositories/settings_export_import_service.dart';
import 'package:tea_fala/data/repositories/phrase_history_service.dart';
import 'package:tea_fala/presentation/screens/print_board_screen.dart';

/// Tela de Configurações do TEA Fala.
class SettingsScreen extends StatefulWidget {
  final ThemeService theme;
  final LanguageService language;
  final AppStateNotifier appState;
  final TranslationService tr;
  final AudioRecordService audioRecord;
  final ValueChanged<AppLanguage> onLanguageChanged;
  final ValueChanged<AppThemeMode> onThemeChanged;

  const SettingsScreen({
    super.key,
    required this.theme,
    required this.language,
    required this.appState,
    required this.tr,
    required this.audioRecord,
    required this.onLanguageChanged,
    required this.onThemeChanged,
  });

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  Future<void> _deleteSavedPhrases() async {
    final tr = widget.tr;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(tr.t('deleteSavedPhrases')),
        content: Text(tr.t('deleteSavedPhrasesConfirm')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(tr.t('cancel')),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(tr.t('delete')),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    var result = 'savedPhrasesDeleted';
    try {
      await PhraseHistoryService.instance.clearHistory();
    } catch (_) {
      result = 'savedPhrasesDeleteError';
    }
    if (mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(tr.t(result))));
    }
  }

  Future<void> _deleteLegacyAudio() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(widget.tr.t('deleteLegacyAudio')),
        content: Text(widget.tr.t('deleteLegacyAudioConfirm')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(widget.tr.t('cancel')),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(widget.tr.t('delete')),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    var result = 'legacyAudioDeleted';
    try {
      await CustomAudioRepository.instance.deleteLegacyRecordings();
    } catch (_) {
      result = 'legacyAudioDeleteError';
    }
    if (mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(widget.tr.t(result))));
    }
  }

  /// Abre o cliente de e-mail para contatar o desenvolvedor.
  Future<void> _contactDeveloper() async {
    final success = await ContactService.instance.contactDeveloper();
    if (!success && mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(widget.tr.t('emailError'))));
    }
  }

  /// Exporta configurações.
  Future<void> _exportSettings() async {
    final success = await SettingsExportImportService.instance.exportSettings(
      theme: widget.theme,
      language: widget.language,
      appState: widget.appState,
      appVersion: '1.1.1',
    );
    if (!success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Erro ao exportar configurações.')),
      );
    }
  }

  /// Importa configurações de um arquivo compartilhado.
  Future<void> _importSettings() async {
    // Este método seria chamado quando o app receber um arquivo compartilhado.
    // Por enquanto, mostramos uma mensagem informativa.
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Use o botão Compartilhar para importar configurações.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.tr.t('settings')), centerTitle: true),
      body: ListView(
        children: [
          // Seção: Tema
          ListTile(
            leading: const Icon(Icons.palette),
            title: Text(widget.tr.t('theme')),
            subtitle: Text(
              widget.theme.mode == AppThemeMode.light
                  ? widget.tr.t('themeLight')
                  : widget.theme.mode == AppThemeMode.dark
                  ? widget.tr.t('themeDark')
                  : widget.tr.t('themeSystem'),
            ),
            trailing: DropdownButton<AppThemeMode>(
              value: widget.theme.mode,
              items: [
                DropdownMenuItem(
                  value: AppThemeMode.light,
                  child: Text(widget.tr.t('themeLight')),
                ),
                DropdownMenuItem(
                  value: AppThemeMode.dark,
                  child: Text(widget.tr.t('themeDark')),
                ),
                DropdownMenuItem(
                  value: AppThemeMode.system,
                  child: Text(widget.tr.t('themeSystem')),
                ),
              ],
              onChanged: (value) async {
                if (value != null) {
                  await widget.theme.setMode(value);
                  widget.onThemeChanged(value);
                }
              },
            ),
          ),
          const Divider(),

          // Seção: Idioma
          ListTile(
            leading: const Icon(Icons.translate),
            title: Text(widget.tr.t('language')),
            subtitle: Text(widget.language.language.name),
            trailing: DropdownButton<AppLanguage>(
              value: widget.language.language,
              items: AppLanguage.values
                  .map(
                    (lang) =>
                        DropdownMenuItem(value: lang, child: Text(lang.name)),
                  )
                  .toList(),
              onChanged: (lang) async {
                if (lang != null) {
                  await widget.language.setLanguage(lang);
                  widget.onLanguageChanged(lang);
                }
              },
            ),
          ),
          const Divider(),

          // Seção: Modo somente imagens
          ListTile(
            leading: const Icon(Icons.image),
            title: Text(widget.tr.t('imagesOnlyMode')),
            subtitle: Text(widget.tr.t('imagesOnlyModeDescription')),
            trailing: Switch(
              value: widget.appState.imagesOnly,
              onChanged: (value) async {
                await widget.appState.setImagesOnly(value);
              },
            ),
          ),
          const Divider(),

          ListTile(
            leading: const Icon(Icons.add_reaction_outlined),
            title: Text(widget.tr.t('customIcons')),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => CustomIconsScreen(tr: widget.tr),
                ),
              );
            },
          ),

          // Seção: Exportar/Importar
          ListTile(
            leading: const Icon(Icons.upload, color: Colors.green),
            title: Text('Exportar Configurações'),
            subtitle: Text('Salvar tema, idioma e modo imagens'),
            trailing: const Icon(Icons.open_in_new),
            onTap: _exportSettings,
          ),
          ListTile(
            leading: const Icon(Icons.download, color: Colors.orange),
            title: Text('Importar Configurações'),
            subtitle: Text('Carregar configurações salvas'),
            trailing: const Icon(Icons.open_in_new),
            onTap: _importSettings,
          ),
          const Divider(),

          ListTile(
            leading: const Icon(Icons.print_outlined),
            title: Text(widget.tr.t('printBoard')),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => PrintBoardScreen(tr: widget.tr),
              ),
            ),
          ),

          // Seção: Privacidade
          ListTile(
            leading: const Icon(Icons.privacy_tip_outlined),
            title: Text(widget.tr.t('privacy')),
            subtitle: Text(widget.tr.t('privacyNotice')),
          ),
          ListTile(
            leading: const Icon(Icons.delete_outline),
            title: Text(widget.tr.t('deleteSavedPhrases')),
            onTap: _deleteSavedPhrases,
          ),
          ListTile(
            leading: const Icon(Icons.delete_outline),
            title: Text(widget.tr.t('deleteLegacyAudio')),
            onTap: _deleteLegacyAudio,
          ),
          const Divider(),

          // Seção: Contato com desenvolvedor
          ListTile(
            leading: const Icon(Icons.email, color: Colors.blue),
            title: Text(widget.tr.t('contactDeveloper')),
            subtitle: Text(ContactService.developerEmail),
            trailing: const Icon(Icons.open_in_new),
            onTap: _contactDeveloper,
          ),
        ],
      ),
    );
  }
}
