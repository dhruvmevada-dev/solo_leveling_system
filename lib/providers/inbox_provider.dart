import 'package:flutter/foundation.dart';
import '../data/models/inbox_item.dart';
import '../data/services/csv_storage_service.dart';

class InboxProvider extends ChangeNotifier {
  final CsvStorageService _storage = CsvStorageService();

  List<InboxItem> _items = [];
  bool _isLoading = true;

  List<InboxItem> get items => List.unmodifiable(_items);
  bool get isLoading => _isLoading;

  List<InboxItem> get activeItems =>
      _items.where((i) => !i.isArchived).toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

  List<InboxItem> get archivedItems =>
      _items.where((i) => i.isArchived).toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

  List<InboxItem> get linkItems =>
      activeItems.where((i) => i.hasLink).toList();

  Future<void> init() async {
    _isLoading = true;
    notifyListeners();
    await _storage.init();
    _items = await _storage.loadInbox();
    _isLoading = false;
    notifyListeners();
  }

  Future<void> reloadFromStorage() async {
    _items = await _storage.loadInbox();
    notifyListeners();
  }

  Future<void> addQuickie(String content, {String? label}) async {
    final trimmed = content.trim();
    if (trimmed.isEmpty) return;
    final item = InboxItem(content: trimmed, label: label);
    _items.insert(0, item);
    await _storage.saveInbox(_items);
    notifyListeners();
  }

  Future<void> updateItem(InboxItem updated) async {
    final idx = _items.indexWhere((i) => i.id == updated.id);
    if (idx != -1) {
      _items[idx] = updated;
      await _storage.saveInbox(_items);
      notifyListeners();
    }
  }

  Future<void> toggleArchive(String id) async {
    final idx = _items.indexWhere((i) => i.id == id);
    if (idx != -1) {
      _items[idx] = _items[idx].copyWith(isArchived: !_items[idx].isArchived);
      await _storage.saveInbox(_items);
      notifyListeners();
    }
  }

  Future<void> deleteItem(String id) async {
    _items.removeWhere((i) => i.id == id);
    await _storage.saveInbox(_items);
    notifyListeners();
  }
}
