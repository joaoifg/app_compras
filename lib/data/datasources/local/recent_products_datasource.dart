import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

const String _keyRecentProductNames = 'recent_product_names';
const int _maxRecent = 20;

/// Armazena e recupera os últimos nomes de produtos usados (para sugestões).
class RecentProductsDataSource {
  final SharedPreferences _prefs;

  RecentProductsDataSource(this._prefs);

  Future<List<String>> getRecentNames() async {
    final json = _prefs.getString(_keyRecentProductNames);
    if (json == null) return [];
    try {
      final list = jsonDecode(json) as List<dynamic>;
      return list.map((e) => e as String).toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> addRecentName(String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    final list = await getRecentNames();
    final updated = [trimmed, ...list.where((n) => n.toLowerCase() != trimmed.toLowerCase())].take(_maxRecent).toList();
    await _prefs.setString(_keyRecentProductNames, jsonEncode(updated));
  }
}
