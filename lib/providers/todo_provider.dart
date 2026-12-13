import 'package:flutter/foundation.dart';
import '../data/models/todo_item.dart';
import '../data/services/csv_storage_service.dart';
import 'quest_provider.dart';

class TodoProvider extends ChangeNotifier {
  final CsvStorageService _storage = CsvStorageService();
  final QuestProvider _questProvider;

  List<TodoItem> _todos = [];
  bool _isLoading = true;

  TodoProvider(this._questProvider);

  List<TodoItem> get todos => List.unmodifiable(_todos);
  bool get isLoading => _isLoading;

  List<TodoItem> get pendingTodos =>
      _todos.where((t) => !t.isDone).toList()
        ..sort((a, b) {
          // Lower enum index = higher rarity (legendary=0, epic=1, rare=2, common=3)
          final rCmp = a.rarity.index.compareTo(b.rarity.index);
          if (rCmp != 0) return rCmp;
          if (a.dueDate != null && b.dueDate != null) {
            return a.dueDate!.compareTo(b.dueDate!);
          }
          if (a.dueDate != null) return -1;
          if (b.dueDate != null) return 1;
          return b.createdAt.compareTo(a.createdAt);
        });

  List<TodoItem> get completedTodos =>
      _todos.where((t) => t.isDone).toList()
        ..sort((a, b) =>
            (b.completedAt ?? b.createdAt).compareTo(a.completedAt ?? a.createdAt));

  Future<void> init() async {
    _isLoading = true;
    notifyListeners();
    await _storage.init();
    _todos = await _storage.loadTodos();
    _isLoading = false;
    notifyListeners();
  }

  Future<void> reloadFromStorage() async {
    _todos = await _storage.loadTodos();
    notifyListeners();
  }

  Future<void> addTodo(TodoItem item) async {
    _todos.insert(0, item);
    await _storage.saveTodos(_todos);
    notifyListeners();
  }

  Future<void> updateTodo(TodoItem updated) async {
    final idx = _todos.indexWhere((t) => t.id == updated.id);
    if (idx != -1) {
      _todos[idx] = updated;
      await _storage.saveTodos(_todos);
      notifyListeners();
    }
  }

  Future<void> deleteTodo(String id) async {
    _todos.removeWhere((t) => t.id == id);
    await _storage.saveTodos(_todos);
    notifyListeners();
  }

  Future<void> clearCompleted() async {
    _todos.removeWhere((t) => t.isDone);
    await _storage.saveTodos(_todos);
    notifyListeners();
  }

  Future<LevelUpResult> toggleTodo(String id) async {
    final idx = _todos.indexWhere((t) => t.id == id);
    if (idx == -1) {
      return LevelUpResult(didLevelUp: false, newLevel: _questProvider.hunter.level);
    }

    final item = _todos[idx];
    final markingDone = !item.isDone;
    _todos[idx] = item.copyWith(
      isDone: markingDone,
      completedAt: markingDone ? DateTime.now() : null,
    );
    await _storage.saveTodos(_todos);

    if (markingDone && item.xpReward > 0) {
      final result = await _questProvider.awardExternalXp(item.xpReward);
      notifyListeners();
      return result;
    }

    notifyListeners();
    return LevelUpResult(didLevelUp: false, newLevel: _questProvider.hunter.level);
  }
}
