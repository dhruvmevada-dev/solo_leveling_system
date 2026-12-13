import 'dart:convert';
import 'dart:io';
import 'package:csv/csv.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/hunter.dart';
import '../models/quest.dart';
import '../models/habit.dart';
import '../models/reminder.dart';
import '../models/todo_item.dart';
import '../models/note_item.dart';
import '../models/inbox_item.dart';
import 'sample_data_factory.dart';

class MigrationSummary {
  final bool didMigrate;
  final bool hasLegacyPrefsRemaining;
  final int questsCount;
  final int habitsCount;
  final int remindersCount;
  final bool hadHunter;

  const MigrationSummary({
    this.didMigrate = false,
    this.hasLegacyPrefsRemaining = false,
    this.questsCount = 0,
    this.habitsCount = 0,
    this.remindersCount = 0,
    this.hadHunter = false,
  });

  int get totalItems => questsCount + habitsCount + remindersCount + (hadHunter ? 1 : 0);
}

class CsvImportResult {
  final bool success;
  final String message;
  final int quests;
  final int habits;
  final int reminders;
  final int todos;
  final int notes;
  final int inbox;
  final bool hasHunter;

  const CsvImportResult({
    required this.success,
    required this.message,
    this.quests = 0,
    this.habits = 0,
    this.reminders = 0,
    this.todos = 0,
    this.notes = 0,
    this.inbox = 0,
    this.hasHunter = false,
  });

  int get total => quests + habits + reminders + todos + notes + inbox + (hasHunter ? 1 : 0);
}

/// Single-source-of-truth CSV storage engine.
///
/// NOTE: Flutter's `assets/` folder is read-only inside compiled APKs/IPAs,
/// so the live editable CSV resides in the app's documents directory:
/// `<appDocDir>/solo_system_data.csv`.
/// A template seed CSV is bundled at `assets/data/solo_system_data.csv`.
///
/// Legacy SharedPreferences data is automatically migrated into CSV on first
/// run without deleting the old SharedPreferences copy until the user confirms.
class CsvStorageService {
  static final CsvStorageService _instance = CsvStorageService._internal();
  factory CsvStorageService() => _instance;
  CsvStorageService._internal();

  static const String csvFileName = 'solo_system_data.csv';
  static const String assetSeedPath = 'assets/data/solo_system_data.csv';
  static const List<String> _headers = [
    'entity_type',
    'id',
    'updated_at',
    'payload_json',
  ];

  // Legacy SharedPreferences keys from v1
  static const String _legacyQuestsKey = 'quests';
  static const String _legacyHunterKey = 'hunter';
  static const String _legacyHabitsKey = 'habits';
  static const String _legacyRemindersKey = 'reminders';

  bool _initialized = false;
  late File _csvFile;

  // In-memory mirror backed directly by the CSV file
  Hunter? _hunter;
  List<Quest> _quests = [];
  List<Habit> _habits = [];
  List<Reminder> _reminders = [];
  List<TodoItem> _todos = [];
  List<NoteItem> _notes = [];
  List<InboxItem> _inbox = [];
  bool _sampleHandled = false;

  MigrationSummary _migrationSummary = const MigrationSummary();
  MigrationSummary get migrationSummary => _migrationSummary;
  File get csvFile => _csvFile;
  String get csvFilePath => _csvFile.path;

  Future<void> init() async {
    if (_initialized) return;

    final dir = await getApplicationDocumentsDirectory();
    _csvFile = File('${dir.path}/$csvFileName');

    if (await _csvFile.exists()) {
      final raw = await _csvFile.readAsString();
      _parseCsvIntoMemory(raw);
      final hasLegacy = await _checkHasLegacyPrefs();
      _migrationSummary = MigrationSummary(hasLegacyPrefsRemaining: hasLegacy);
      if (!_sampleHandled && _isAllEmpty) {
        _applySampleData();
        await _flushToCsv();
      }
    } else {
      // First run with CSV engine: check for existing SharedPreferences data!
      final migrated = await _tryMigrateFromSharedPreferences();
      if (!migrated) {
        await _tryLoadAssetSeed();
        if (!_sampleHandled && _isAllEmpty) {
          _applySampleData();
        }
        await _flushToCsv();
      } else {
        _sampleHandled = true;
        await _flushToCsv();
      }
    }

    _initialized = true;
  }

  Future<bool> _checkHasLegacyPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.containsKey(_legacyHunterKey) ||
          prefs.containsKey(_legacyQuestsKey) ||
          prefs.containsKey(_legacyHabitsKey) ||
          prefs.containsKey(_legacyRemindersKey);
    } catch (_) {
      return false;
    }
  }

  /// Automatically rescues all old SharedPreferences data into the CSV file.
  /// Leaves the legacy SharedPreferences untouched as a safety backup.
  Future<bool> _tryMigrateFromSharedPreferences() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final hunterRaw = prefs.getString(_legacyHunterKey);
      final questsRaw = prefs.getString(_legacyQuestsKey);
      final habitsRaw = prefs.getString(_legacyHabitsKey);
      final remindersRaw = prefs.getString(_legacyRemindersKey);

      final hasAny = hunterRaw != null ||
          questsRaw != null ||
          habitsRaw != null ||
          remindersRaw != null;

      if (!hasAny) return false;

      if (hunterRaw != null) {
        try {
          _hunter = Hunter.fromJson(Map<String, dynamic>.from(json.decode(hunterRaw)));
        } catch (e) {
          debugPrint('Legacy hunter parse error: $e');
        }
      }

      if (questsRaw != null) {
        try {
          final list = json.decode(questsRaw) as List<dynamic>;
          _quests = list
              .map((q) => Quest.fromJson(Map<String, dynamic>.from(q)))
              .toList();
        } catch (e) {
          debugPrint('Legacy quests parse error: $e');
        }
      }

      if (habitsRaw != null) {
        try {
          final list = json.decode(habitsRaw) as List<dynamic>;
          _habits = list
              .map((h) => Habit.fromJson(Map<String, dynamic>.from(h)))
              .toList();
        } catch (e) {
          debugPrint('Legacy habits parse error: $e');
        }
      }

      if (remindersRaw != null) {
        try {
          final list = json.decode(remindersRaw) as List<dynamic>;
          _reminders = list
              .map((r) => Reminder.fromJson(Map<String, dynamic>.from(r)))
              .toList();
        } catch (e) {
          debugPrint('Legacy reminders parse error: $e');
        }
      }

      await _flushToCsv();

      _migrationSummary = MigrationSummary(
        didMigrate: true,
        hasLegacyPrefsRemaining: true,
        hadHunter: _hunter != null,
        questsCount: _quests.length,
        habitsCount: _habits.length,
        remindersCount: _reminders.length,
      );

      return true;
    } catch (e) {
      debugPrint('SharedPreferences migration error: $e');
      return false;
    }
  }

  Future<void> clearLegacySharedPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_legacyHunterKey);
    await prefs.remove(_legacyQuestsKey);
    await prefs.remove(_legacyHabitsKey);
    await prefs.remove(_legacyRemindersKey);
    _migrationSummary = MigrationSummary(
      didMigrate: _migrationSummary.didMigrate,
      hasLegacyPrefsRemaining: false,
      hadHunter: _migrationSummary.hadHunter,
      questsCount: _migrationSummary.questsCount,
      habitsCount: _migrationSummary.habitsCount,
      remindersCount: _migrationSummary.remindersCount,
    );
  }

  Future<void> _tryLoadAssetSeed() async {
    try {
      final raw = await rootBundle.loadString(assetSeedPath);
      if (raw.trim().isNotEmpty) {
        _parseCsvIntoMemory(raw);
      }
    } catch (_) {
      // No seed data or asset empty — fine.
    }
  }

  bool get _isAllEmpty =>
      _quests.isEmpty &&
      _habits.isEmpty &&
      _reminders.isEmpty &&
      _todos.isEmpty &&
      _notes.isEmpty &&
      _inbox.isEmpty;

  bool get hasSampleData =>
      _quests.any((e) => SampleDataFactory.isSampleId(e.id)) ||
      _habits.any((e) => SampleDataFactory.isSampleId(e.id)) ||
      _reminders.any((e) => SampleDataFactory.isSampleId(e.id)) ||
      _todos.any((e) => SampleDataFactory.isSampleId(e.id)) ||
      _notes.any((e) => SampleDataFactory.isSampleId(e.id)) ||
      _inbox.any((e) => SampleDataFactory.isSampleId(e.id));

  int get sampleDataCount =>
      _quests.where((e) => SampleDataFactory.isSampleId(e.id)).length +
      _habits.where((e) => SampleDataFactory.isSampleId(e.id)).length +
      _reminders.where((e) => SampleDataFactory.isSampleId(e.id)).length +
      _todos.where((e) => SampleDataFactory.isSampleId(e.id)).length +
      _notes.where((e) => SampleDataFactory.isSampleId(e.id)).length +
      _inbox.where((e) => SampleDataFactory.isSampleId(e.id)).length;

  void _applySampleData() {
    final bundle = SampleDataFactory.create();
    _hunter ??= bundle.hunter;
    final existingQuestIds = _quests.map((e) => e.id).toSet();
    final existingHabitIds = _habits.map((e) => e.id).toSet();
    final existingRemIds = _reminders.map((e) => e.id).toSet();
    final existingTodoIds = _todos.map((e) => e.id).toSet();
    final existingNoteIds = _notes.map((e) => e.id).toSet();
    final existingInboxIds = _inbox.map((e) => e.id).toSet();

    _quests.addAll(bundle.quests.where((e) => !existingQuestIds.contains(e.id)));
    _habits.addAll(bundle.habits.where((e) => !existingHabitIds.contains(e.id)));
    _reminders.addAll(bundle.reminders.where((e) => !existingRemIds.contains(e.id)));
    _todos.addAll(bundle.todos.where((e) => !existingTodoIds.contains(e.id)));
    _notes.addAll(bundle.notes.where((e) => !existingNoteIds.contains(e.id)));
    _inbox.addAll(bundle.inbox.where((e) => !existingInboxIds.contains(e.id)));
    _sampleHandled = true;
  }

  Future<void> loadSampleData() async {
    await init();
    _applySampleData();
    await _flushToCsv();
  }

  Future<int> deleteSampleData() async {
    await init();
    final removed = sampleDataCount;
    _quests.removeWhere((e) => SampleDataFactory.isSampleId(e.id));
    _habits.removeWhere((e) => SampleDataFactory.isSampleId(e.id));
    _reminders.removeWhere((e) => SampleDataFactory.isSampleId(e.id));
    _todos.removeWhere((e) => SampleDataFactory.isSampleId(e.id));
    _notes.removeWhere((e) => SampleDataFactory.isSampleId(e.id));
    _inbox.removeWhere((e) => SampleDataFactory.isSampleId(e.id));
    _sampleHandled = true;
    await _flushToCsv();
    return removed;
  }

  void _parseCsvIntoMemory(String raw) {
    _hunter = null;
    _quests = [];
    _habits = [];
    _reminders = [];
    _todos = [];
    _notes = [];
    _inbox = [];
    _sampleHandled = false;

    if (raw.trim().isEmpty) return;

    final rows = const CsvToListConverter(eol: '\n').convert(raw.replaceAll('\r\n', '\n'));
    if (rows.isEmpty) return;

    // Skip header row if present
    final startIdx = (rows.first.isNotEmpty &&
            rows.first.first.toString().trim().toLowerCase() == 'entity_type')
        ? 1
        : 0;

    for (int i = startIdx; i < rows.length; i++) {
      final row = rows[i];
      if (row.length < 4) continue;
      final type = row[0].toString().trim().toLowerCase();
      final payloadRaw = row[3].toString();
      if (payloadRaw.trim().isEmpty) continue;

      try {
        final map = Map<String, dynamic>.from(json.decode(payloadRaw));
        switch (type) {
          case 'hunter':
            _hunter = Hunter.fromJson(map);
          case 'quest':
            _quests.add(Quest.fromJson(map));
          case 'habit':
            _habits.add(Habit.fromJson(map));
          case 'reminder':
            _reminders.add(Reminder.fromJson(map));
          case 'todo':
            _todos.add(TodoItem.fromJson(map));
          case 'note':
            _notes.add(NoteItem.fromJson(map));
          case 'inbox':
            _inbox.add(InboxItem.fromJson(map));
          case 'meta':
            if (row[1].toString().trim() == 'sample_handled') {
              _sampleHandled = map['handled'] == true;
            }
        }
      } catch (e) {
        debugPrint('Skipping malformed CSV row $i ($type): $e');
      }
    }
  }

  Future<void> _flushToCsv() async {
    final now = DateTime.now().toIso8601String();
    final List<List<dynamic>> rows = [_headers];

    if (_hunter != null) {
      rows.add(['hunter', 'hunter', now, json.encode(_hunter!.toJson())]);
    }
    for (final q in _quests) {
      rows.add(['quest', q.id, (q.completedAt ?? q.createdAt).toIso8601String(), json.encode(q.toJson())]);
    }
    for (final h in _habits) {
      rows.add(['habit', h.id, (h.lastCompletedDate ?? h.createdAt).toIso8601String(), json.encode(h.toJson())]);
    }
    for (final r in _reminders) {
      rows.add(['reminder', r.id, r.updatedAt.toIso8601String(), json.encode(r.toJson())]);
    }
    for (final t in _todos) {
      rows.add(['todo', t.id, (t.completedAt ?? t.createdAt).toIso8601String(), json.encode(t.toJson())]);
    }
    for (final n in _notes) {
      rows.add(['note', n.id, n.updatedAt.toIso8601String(), json.encode(n.toJson())]);
    }
    for (final item in _inbox) {
      rows.add(['inbox', item.id, item.createdAt.toIso8601String(), json.encode(item.toJson())]);
    }
    if (_sampleHandled) {
      rows.add(['meta', 'sample_handled', now, json.encode({'handled': true})]);
    }

    final csvString = const ListToCsvConverter(eol: '\n').convert(rows);

    // Atomic write: write temp file then rename so CSV is never half-written
    final tempFile = File('${_csvFile.path}.tmp');
    await tempFile.writeAsString(csvString, flush: true);
    if (await _csvFile.exists()) {
      await _csvFile.delete();
    }
    await tempFile.rename(_csvFile.path);
  }

  // ── Public Import / Export ─────────────────────────────────
  Future<File> getExportableCsvFile() async {
    await init();
    await _flushToCsv();
    return _csvFile;
  }

  Future<int> getCsvFileSizeBytes() async {
    await init();
    if (!await _csvFile.exists()) return 0;
    return await _csvFile.length();
  }

  Future<CsvImportResult> importFromCsvContent(String rawCsv) async {
    try {
      await init();
      final rows = const CsvToListConverter(eol: '\n')
          .convert(rawCsv.replaceAll('\r\n', '\n'));
      if (rows.isEmpty) {
        return const CsvImportResult(
          success: false,
          message: 'CSV file is empty.',
        );
      }

      // Validate header
      final firstCell = rows.first.isNotEmpty
          ? rows.first.first.toString().trim().toLowerCase()
          : '';
      if (firstCell != 'entity_type') {
        return const CsvImportResult(
          success: false,
          message: 'Invalid CSV format. Expected "entity_type,id,updated_at,payload_json".',
        );
      }

      _parseCsvIntoMemory(rawCsv);
      await _flushToCsv();

      return CsvImportResult(
        success: true,
        message: 'Data restored successfully.',
        hasHunter: _hunter != null,
        quests: _quests.length,
        habits: _habits.length,
        reminders: _reminders.length,
        todos: _todos.length,
        notes: _notes.length,
        inbox: _inbox.length,
      );
    } catch (e) {
      return CsvImportResult(
        success: false,
        message: 'Import failed: $e',
      );
    }
  }

  // ── Hunter ─────────────────────────────────────────────────
  Future<Hunter?> loadHunter() async => _hunter;
  Future<void> saveHunter(Hunter hunter) async {
    _hunter = hunter;
    await _flushToCsv();
  }

  // ── Quests ─────────────────────────────────────────────────
  Future<List<Quest>> loadQuests() async => List<Quest>.from(_quests);
  Future<void> saveQuests(List<Quest> quests) async {
    _quests = List<Quest>.from(quests);
    await _flushToCsv();
  }

  // ── Habits ─────────────────────────────────────────────────
  Future<List<Habit>> loadHabits() async => List<Habit>.from(_habits);
  Future<void> saveHabits(List<Habit> habits) async {
    _habits = List<Habit>.from(habits);
    await _flushToCsv();
  }

  // ── Reminders ──────────────────────────────────────────────
  Future<List<Reminder>> loadReminders() async => List<Reminder>.from(_reminders);
  Future<void> saveReminders(List<Reminder> reminders) async {
    _reminders = List<Reminder>.from(reminders);
    await _flushToCsv();
  }

  // ── Todos ──────────────────────────────────────────────────
  Future<List<TodoItem>> loadTodos() async => List<TodoItem>.from(_todos);
  Future<void> saveTodos(List<TodoItem> todos) async {
    _todos = List<TodoItem>.from(todos);
    await _flushToCsv();
  }

  // ── Notes ──────────────────────────────────────────────────
  Future<List<NoteItem>> loadNotes() async => List<NoteItem>.from(_notes);
  Future<void> saveNotes(List<NoteItem> notes) async {
    _notes = List<NoteItem>.from(notes);
    await _flushToCsv();
  }

  // ── Inbox / Quickies ───────────────────────────────────────
  Future<List<InboxItem>> loadInbox() async => List<InboxItem>.from(_inbox);
  Future<void> saveInbox(List<InboxItem> items) async {
    _inbox = List<InboxItem>.from(items);
    await _flushToCsv();
  }

  // ── Reset All ──────────────────────────────────────────────
  Future<void> clearAll() async {
    _hunter = Hunter(name: 'Hunter');
    _quests = [];
    _habits = [];
    _reminders = [];
    _todos = [];
    _notes = [];
    _inbox = [];
    _sampleHandled = true;
    await _flushToCsv();
  }

  /// Counts for Settings overview
  Map<String, int> get counts => {
        'Quests': _quests.length,
        'Habits': _habits.length,
        'Reminders': _reminders.length,
        'Todos': _todos.length,
        'Notes': _notes.length,
        'Inbox': _inbox.length,
      };
}
