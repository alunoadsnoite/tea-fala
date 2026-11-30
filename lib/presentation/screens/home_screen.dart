import 'package:flutter/material.dart';
import 'package:tea_fala/core/language/translation_service.dart';
import 'package:tea_fala/core/theme/app_state_notifier.dart';
import 'package:tea_fala/core/theme/tts_service.dart';
import 'package:tea_fala/core/theme/audio_record_service.dart';
import 'package:tea_fala/data/repositories/communication_repository.dart';
import 'package:tea_fala/data/repositories/custom_icon_repository.dart';
import 'package:tea_fala/presentation/screens/categoria_screen.dart';
import 'package:tea_fala/presentation/screens/frase_screen.dart';

/// Tela inicial: grid de categorias de comunicação.
class HomeScreen extends StatefulWidget {
  final TtsService tts;
  final AudioRecordService audioRecord;
  final AppStateNotifier appState;
  final TranslationService tr;

  const HomeScreen({
    super.key,
    required this.tts,
    required this.audioRecord,
    required this.appState,
    required this.tr,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Map<String, int> _customCounts = {};

  @override
  void initState() {
    super.initState();
    _loadCounts();
  }

  Future<void> _loadCounts() async {
    final items = await CustomIconRepository.instance.getAll();
    final counts = <String, int>{};
    for (final item in items) {
      counts.update(item.categoryId, (count) => count + 1, ifAbsent: () => 1);
    }
    if (mounted) setState(() => _customCounts = counts);
  }

  @override
  Widget build(BuildContext context) {
    final tr = widget.tr;
    final repo = CommunicationRepository.instance;
    final categories = repo.categories;

    return Scaffold(
      appBar: AppBar(
        title: Text(tr.t('appTitle')),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            tooltip: tr.t('settings'),
            onPressed: () async {
              await Navigator.pushNamed(context, '/settings');
              if (mounted) await _loadCounts();
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Card de emergência em destaque
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            child: ElevatedButton.icon(
              icon: const Icon(Icons.emergency),
              label: Text(tr.t('sos'), style: const TextStyle(fontSize: 18)),
              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.error,
                foregroundColor: Theme.of(context).colorScheme.onError,
                minimumSize: const Size(double.infinity, 56),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              onPressed: () => Navigator.pushNamed(context, '/emergency'),
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.9,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
              ),
              itemCount: categories.length,
              itemBuilder: (context, index) {
                final cat = categories[index];
                return _CategoriaCard(
                  emoji: cat.emoji,
                  nome: tr.t(cat.nameKey),
                  total:
                      '${repo.itemsByCategory(cat.id).length + (_customCounts[cat.id] ?? 0)} ${tr.t('iconCount')}',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => CategoriaScreen(
                          categoria: cat,
                          tts: widget.tts,
                          audioRecord: widget.audioRecord,
                          appState: widget.appState,
                          tr: tr,
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => FraseScreen(tts: widget.tts, tr: tr),
            ),
          );
        },
        icon: const Icon(Icons.chat_bubble_outline),
        label: Text(tr.t('phrase')),
      ),
    );
  }
}

/// Card de categoria na tela inicial.
class _CategoriaCard extends StatelessWidget {
  final String emoji;
  final String nome;
  final String total;
  final VoidCallback onTap;

  const _CategoriaCard({
    required this.emoji,
    required this.nome,
    required this.total,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24),
      child: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(emoji, style: const TextStyle(fontSize: 56)),
            const SizedBox(height: 16),
            Text(
              nome,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              total,
              style: TextStyle(
                fontSize: 14,
                color: Theme.of(context).textTheme.bodySmall?.color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
