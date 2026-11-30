import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:tea_fala/data/models/communication_item.dart';

/// Repositório de ícones personalizados.
/// Gerencia itens de comunicação personalizados criados pelo usuário.
class CustomIconRepository {
  CustomIconRepository._();
  static final CustomIconRepository instance = CustomIconRepository._();

  static const String _key = 'custom_icon_items';

  /// Carrega todos os ícones personalizados (se houver).
  Future<List<CommunicationItem>> getAll() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null || raw.isEmpty) return [];

    try {
      final List<dynamic> decoded = jsonDecode(raw);
      return decoded
          .whereType<Map<String, dynamic>>()
          .map((item) => CommunicationItem.fromMap(item))
          .toList();
    } catch (e) {
      return [];
    }
  }

  /// Salva um ícone personalizado.
  Future<void> save(CommunicationItem item) async {
    final prefs = await SharedPreferences.getInstance();
    final items = await getAll();
    final existingIndex = items.indexWhere((i) => i.id == item.id);

    if (existingIndex != -1) {
      // Atualiza item existente
      items[existingIndex] = item;
    } else {
      // Adiciona novo item
      items.add(item);
    }

    await _write(prefs, items);
  }

  /// Remove um ícone personalizado pelo ID.
  Future<void> remove(String itemId) async {
    final items = await getAll();
    final filteredItems = items.where((item) => item.id != itemId).toList();
    final prefs = await SharedPreferences.getInstance();
    await _write(prefs, filteredItems);
  }

  Future<void> _write(
    SharedPreferences prefs,
    List<CommunicationItem> items,
  ) async {
    final encoded = jsonEncode(items.map((item) => item.toMap()).toList());
    if (!await prefs.setString(_key, encoded)) {
      throw StateError('Could not save custom icons');
    }
  }

  /// Verifica se um item já existe como personalizado.
  Future<bool> exists(String itemId) async {
    final items = await getAll();
    return items.any((item) => item.id == itemId);
  }
}
