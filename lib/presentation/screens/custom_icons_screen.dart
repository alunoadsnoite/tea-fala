import 'dart:io';

import 'package:flutter/material.dart';
import 'package:tea_fala/core/language/translation_service.dart';
import 'package:tea_fala/core/theme/audio_record_service.dart';
import 'package:tea_fala/data/models/communication_item.dart';
import 'package:tea_fala/data/repositories/communication_repository.dart';
import 'package:tea_fala/data/repositories/custom_icon_repository.dart';

Future<void> _deleteAudio(String? path) async {
  if (path == null) return;
  try {
    final file = File(path);
    if (await file.exists()) await file.delete();
  } on FileSystemException catch (error) {
    debugPrint('Could not delete icon recording: $error');
  }
}

class CustomIconsScreen extends StatefulWidget {
  const CustomIconsScreen({
    super.key,
    required this.tr,
    required this.audioRecord,
  });

  final TranslationService tr;
  final AudioRecordService audioRecord;

  @override
  State<CustomIconsScreen> createState() => _CustomIconsScreenState();
}

class _CustomIconsScreenState extends State<CustomIconsScreen> {
  final _repository = CustomIconRepository.instance;
  final _categories = CommunicationRepository.instance.categories;
  late var _items = _repository.getAll();

  Future<void> _edit([CommunicationItem? item]) async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => _IconEditor(
          item: item,
          categories: _categories,
          tr: widget.tr,
          audioRecord: widget.audioRecord,
        ),
      ),
    );
    if (saved == true && mounted) {
      final items = _repository.getAll();
      setState(() {
        _items = items;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final tr = widget.tr;
    return Scaffold(
      appBar: AppBar(title: Text(tr.t('customIcons'))),
      body: FutureBuilder<List<CommunicationItem>>(
        future: _items,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text(tr.t('iconSaveError')));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final items = snapshot.requireData;
          return ListView(
            padding: const EdgeInsets.only(bottom: 88),
            children: [
              if (items.isEmpty) ListTile(title: Text(tr.t('noCustomIcons'))),
              for (final category in _categories)
                for (final item in items.where(
                  (i) => i.categoryId == category.id,
                ))
                  ListTile(
                    leading: Text(
                      item.emoji,
                      style: const TextStyle(fontSize: 28),
                    ),
                    title: Text(item.label),
                    subtitle: Text(tr.t(category.nameKey)),
                    trailing: const Icon(Icons.edit),
                    onTap: () => _edit(item),
                  ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _edit,
        icon: const Icon(Icons.add),
        label: Text(tr.t('addCustomIcon')),
      ),
    );
  }
}

class _IconEditor extends StatefulWidget {
  const _IconEditor({
    required this.item,
    required this.categories,
    required this.tr,
    required this.audioRecord,
  });

  final CommunicationItem? item;
  final List<CommunicationCategory> categories;
  final TranslationService tr;
  final AudioRecordService audioRecord;

  @override
  State<_IconEditor> createState() => _IconEditorState();
}

class _IconEditorState extends State<_IconEditor> {
  final _form = GlobalKey<FormState>();
  late final _emoji = TextEditingController(text: widget.item?.emoji);
  late final _label = TextEditingController(text: widget.item?.label);
  late String _categoryId =
      widget.item?.categoryId ?? widget.categories.first.id;
  late String? _audioPath = widget.item?.audioPath;
  bool _recording = false;
  bool _busy = false;
  bool _saved = false;

  @override
  void dispose() {
    _emoji.dispose();
    _label.dispose();
    if (_recording) widget.audioRecord.cancel();
    if (!_saved && _audioPath != widget.item?.audioPath) {
      _deleteAudio(_audioPath);
    }
    super.dispose();
  }

  void _showError(String key) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(widget.tr.t(key))));
  }

  Future<void> _record() async {
    setState(() => _busy = true);
    try {
      if (_recording) {
        final path = await widget.audioRecord.stop();
        if (!mounted) {
          await _deleteAudio(path);
          return;
        }
        if (path == null) {
          _showError('errorRecording');
          return;
        }
        final previous = _audioPath;
        setState(() {
          _recording = false;
          _audioPath = path;
        });
        if (previous != widget.item?.audioPath) await _deleteAudio(previous);
      } else {
        if (!await widget.audioRecord.init()) {
          if (mounted) _showError('permissionMicrophone');
          return;
        }
        if (!mounted) return;
        final path = await widget.audioRecord.start();
        if (!mounted) {
          if (path != null) await widget.audioRecord.cancel();
          return;
        }
        setState(() => _recording = path != null);
        if (path == null) _showError('errorRecording');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _removeAudio() async {
    final previous = _audioPath;
    setState(() => _audioPath = null);
    if (previous != widget.item?.audioPath) await _deleteAudio(previous);
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    final old = widget.item;
    final label = _label.text.trim();
    try {
      await CustomIconRepository.instance.save(
        CommunicationItem(
          id: old?.id ?? 'custom_${DateTime.now().microsecondsSinceEpoch}',
          label: label,
          emoji: _emoji.text.trim(),
          ttsText: label,
          categoryId: _categoryId,
          isCustom: true,
          audioPath: _audioPath,
        ),
      );
      _saved = true;
      if (old?.audioPath != _audioPath) await _deleteAudio(old?.audioPath);
      if (mounted) Navigator.pop(context, true);
    } catch (_) {
      if (mounted) _showError('iconSaveError');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _delete() async {
    final tr = widget.tr;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(tr.t('delete')),
        content: Text(widget.item!.label),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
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
    setState(() => _busy = true);
    try {
      await CustomIconRepository.instance.remove(widget.item!.id);
      await _deleteAudio(widget.item!.audioPath);
      if (mounted) Navigator.pop(context, true);
    } catch (_) {
      if (mounted) _showError('iconSaveError');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tr = widget.tr;
    final canSave = !_busy && !_recording;
    String? requiredField(String? value) =>
        value == null || value.trim().isEmpty ? tr.t('iconRequired') : null;

    return PopScope(
      canPop: !_busy,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            tr.t(widget.item == null ? 'addCustomIcon' : 'editCustomIcon'),
          ),
        ),
        body: Form(
          key: _form,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              TextFormField(
                controller: _emoji,
                maxLength: 1,
                decoration: const InputDecoration(labelText: 'Emoji'),
                validator: requiredField,
              ),
              TextFormField(
                controller: _label,
                maxLength: 80,
                decoration: InputDecoration(labelText: tr.t('iconLabel')),
                validator: requiredField,
              ),
              DropdownButtonFormField<String>(
                initialValue: _categoryId,
                decoration: InputDecoration(labelText: tr.t('iconCategory')),
                items: [
                  for (final category in widget.categories)
                    DropdownMenuItem(
                      value: category.id,
                      child: Text(tr.t(category.nameKey)),
                    ),
                ],
                onChanged: (value) => setState(() => _categoryId = value!),
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: _busy ? null : _record,
                icon: Icon(_recording ? Icons.stop : Icons.mic),
                label: Text(tr.t(_recording ? 'recordStop' : 'recordAudio')),
              ),
              if (_audioPath != null)
                ListTile(
                  leading: const Icon(Icons.check),
                  title: Text(tr.t('recordSaved')),
                  trailing: IconButton(
                    tooltip: tr.t('removeIconAudio'),
                    onPressed: canSave ? _removeAudio : null,
                    icon: const Icon(Icons.delete_outline),
                  ),
                ),
              FilledButton(
                onPressed: canSave ? _save : null,
                child: Text(tr.t('save')),
              ),
              if (widget.item != null)
                TextButton(
                  onPressed: canSave ? _delete : null,
                  child: Text(tr.t('delete')),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
