import 'package:flutter/foundation.dart';
import '../data/models/note_item.dart';
import '../data/services/csv_storage_service.dart';

class NoteProvider extends ChangeNotifier {
  final CsvStorageService _storage = CsvStorageService();

  List<NoteItem> _notes = [];
  bool _isLoading = true;

  List<NoteItem> get notes => List.unmodifiable(_notes);
  bool get isLoading => _isLoading;

  List<NoteItem> get pinnedNotes =>
      _notes.where((n) => n.isPinned).toList()
        ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));

  List<NoteItem> get otherNotes =>
      _notes.where((n) => !n.isPinned).toList()
        ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));

  Future<void> init() async {
    _isLoading = true;
    notifyListeners();
    await _storage.init();
    _notes = await _storage.loadNotes();
    _isLoading = false;
    notifyListeners();
  }

  Future<void> reloadFromStorage() async {
    _notes = await _storage.loadNotes();
    notifyListeners();
  }

  Future<void> addNote(NoteItem note) async {
    _notes.insert(0, note);
    await _storage.saveNotes(_notes);
    notifyListeners();
  }

  Future<void> updateNote(NoteItem updated) async {
    final idx = _notes.indexWhere((n) => n.id == updated.id);
    if (idx != -1) {
      _notes[idx] = updated;
      await _storage.saveNotes(_notes);
      notifyListeners();
    }
  }

  Future<void> deleteNote(String id) async {
    _notes.removeWhere((n) => n.id == id);
    await _storage.saveNotes(_notes);
    notifyListeners();
  }

  Future<void> togglePin(String id) async {
    final idx = _notes.indexWhere((n) => n.id == id);
    if (idx != -1) {
      final n = _notes[idx];
      _notes[idx] = n.copyWith(isPinned: !n.isPinned);
      await _storage.saveNotes(_notes);
      notifyListeners();
    }
  }
}
