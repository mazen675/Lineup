import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'item.dart';

class TodoStore extends ChangeNotifier {
  static const _key = 'items_v1';
  final _prefs = SharedPreferencesAsync();
  final List<Item> items = [];
  Future<void> _writes = Future.value();
  int _seq = 0;

  int get total => items.where((i) => i.isTask).length;
  int get done => items.where((i) => i.isTask && i.isDone).length;

  Future<void> load() async {
    String? raw;
    try {
      raw = await _prefs.getString(_key);
      if (raw == null) return;
      final list = (jsonDecode(raw) as List).map((e) => Item.fromJson(e as Map<String, dynamic>)).toList()
        ..sort((a, b) => a.order.compareTo(b.order));
      items.addAll(list);
    } catch (e) {
      debugPrint('Could not load items: $e');
      // Keep unreadable data instead of overwriting it on the next save.
      if (raw != null) await _prefs.setString('${_key}_backup', raw);
    }
  }

  // Writes are chained so an older snapshot can never land after a newer one.
  void _commit() {
    for (var i = 0; i < items.length; i++) {
      items[i].order = i;
    }
    notifyListeners();
    final snapshot = jsonEncode([for (final i in items) i.toJson()]);
    _writes = _writes
        .then((_) => _prefs.setString(_key, snapshot))
        .catchError((Object e) => debugPrint('Save failed: $e'));
  }

  void add(ItemType type, {String title = '', String? details}) {
    final id = '${DateTime.now().microsecondsSinceEpoch}_${_seq++}';
    items.insert(0, Item(id: id, type: type, title: title.trim(), details: _clean(details)));
    _commit();
  }

  void edit(Item item, String title, String? details) {
    final t = title.trim();
    if (item.isTask && t.isEmpty) return;
    item.title = t;
    item.details = _clean(details);
    _commit();
  }

  void toggle(Item item) {
    item.isDone = !item.isDone;
    _commit();
  }

  void reorder(int from, int to) {
    if (to > from) to--;
    items.insert(to, items.removeAt(from));
    _commit();
  }

  int remove(Item item) {
    final index = items.indexOf(item);
    if (index >= 0) {
      items.removeAt(index);
      _commit();
    }
    return index;
  }

  void restore(Item item, int index) {
    if (items.any((i) => i.id == item.id)) return;
    items.insert(index.clamp(0, items.length), item);
    _commit();
  }

  void clear() {
    items.clear();
    _commit();
  }

  String? _clean(String? s) => (s == null || s.trim().isEmpty) ? null : s.trim();
}
