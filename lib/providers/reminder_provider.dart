import 'package:flutter/foundation.dart';
import '../data/models/reminder.dart';
import '../data/services/csv_storage_service.dart';

class ReminderProvider extends ChangeNotifier {
  final CsvStorageService _storage = CsvStorageService();

  List<Reminder> _reminders = [];
  bool _isLoading = true;

  List<Reminder> get reminders => List.unmodifiable(_reminders);
  bool get isLoading => _isLoading;

  List<Reminder> get pinnedReminders =>
      _reminders.where((r) => r.isPinned).toList();

  List<Reminder> get unpinnedReminders =>
      _reminders.where((r) => !r.isPinned).toList();

  Future<void> init() async {
    _isLoading = true;
    notifyListeners();
    await _storage.init();
    _reminders = await _storage.loadReminders();
    _isLoading = false;
    notifyListeners();
  }

  Future<void> reloadFromStorage() async {
    _reminders = await _storage.loadReminders();
    notifyListeners();
  }

  Future<void> addReminder(Reminder r) async {
    _reminders.insert(0, r);
    await _storage.saveReminders(_reminders);
    notifyListeners();
  }

  Future<void> updateReminder(Reminder updated) async {
    final idx = _reminders.indexWhere((r) => r.id == updated.id);
    if (idx != -1) {
      _reminders[idx] = updated;
      await _storage.saveReminders(_reminders);
      notifyListeners();
    }
  }

  Future<void> deleteReminder(String id) async {
    _reminders.removeWhere((r) => r.id == id);
    await _storage.saveReminders(_reminders);
    notifyListeners();
  }

  Future<void> togglePin(String id) async {
    final idx = _reminders.indexWhere((r) => r.id == id);
    if (idx != -1) {
      final r = _reminders[idx];
      _reminders[idx] = r.copyWith(isPinned: !r.isPinned);
      await _storage.saveReminders(_reminders);
      notifyListeners();
    }
  }
}
