import 'package:flutter/material.dart';
import 'package:tea_fala/core/language/translation_service.dart';
import 'package:tea_fala/core/theme/tts_service.dart';
import 'package:tea_fala/core/theme/audio_player_service.dart';

/// Tela de Modo Emergência: ajuda rápida em situações de crise.
/// A pessoa pode falar imediatamente os tipos de ajuda disponíveis.
class EmergencyScreen extends StatefulWidget {
  final TtsService tts;
  final TranslationService tr;

  const EmergencyScreen({super.key, required this.tts, required this.tr});

  @override
  State<EmergencyScreen> createState() => _EmergencyScreenState();
}

class _EmergencyScreenState extends State<EmergencyScreen> {
  final _player = AudioPlayerService.instance;
  bool _starting = true;

  @override
  void initState() {
    super.initState();
    _announce();
  }

  Future<void> _announce() async {
    await widget.tts.stop();
    if (!mounted) return;
    final success = await _player.playAsset(
      'audio/sos_${widget.tr.languageCode}.wav',
    );
    if (!mounted) return;
    if (!success) await widget.tts.speak(widget.tr.t('emergencyHelp'));
    if (mounted) setState(() => _starting = false);
  }

  Future<void> _speak(String text) async {
    await _player.stop();
    if (mounted) await widget.tts.speak(text);
  }

  @override
  void dispose() {
    _player.stop();
    widget.tts.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tr = widget.tr;

    return Scaffold(
      appBar: AppBar(
        title: Text(tr.t('sos')),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.close),
            tooltip: tr.t('emergencyClose'),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              // Ícone central
              const Icon(Icons.emergency, size: 64, color: Colors.red),
              const SizedBox(height: 24),
              Text(
                tr.t('sos'),
                style: const TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                tr.t('sosDescription'),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 18,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 24),
              // Opções de emergência
              _EmergencyOption(
                emoji: '🆘',
                texto: tr.t('emergencyHelp'),
                onPressed: _starting
                    ? null
                    : () => _speak(tr.t('emergencyHelp')),
              ),
              const SizedBox(height: 12),
              _EmergencyOption(
                emoji: '🚨',
                texto: tr.t('emergencyDanger'),
                onPressed: _starting
                    ? null
                    : () => _speak(tr.t('emergencyDanger')),
              ),
              const SizedBox(height: 12),
              _EmergencyOption(
                emoji: '🧭',
                texto: tr.t('emergencyLost'),
                onPressed: _starting
                    ? null
                    : () => _speak(tr.t('emergencyLost')),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Botão de emergência com fala imediata.
class _EmergencyOption extends StatelessWidget {
  final String emoji;
  final String texto;
  final VoidCallback? onPressed;

  const _EmergencyOption({
    required this.emoji,
    required this.texto,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: texto,
      child: OutlinedButton.icon(
        icon: Text(emoji, style: const TextStyle(fontSize: 32)),
        label: Text(
          texto,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
        ),
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(double.infinity, 64),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        onPressed: onPressed,
      ),
    );
  }
}
