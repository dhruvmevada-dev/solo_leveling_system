import 'package:uuid/uuid.dart';
import '../../core/utils/formatters.dart';

class NoteItem {
  final String id;
  String title;
  String content;
  List<String> tags;
  bool isPinned;
  DateTime createdAt;
  DateTime updatedAt;

  NoteItem({
    String? id,
    required this.title,
    this.content = '',
    this.tags = const [],
    this.isPinned = false,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : id = id ?? const Uuid().v4(),
        createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  String toTxt() {
    final buf = StringBuffer();
    buf.writeln('NOTE: $title');
    if (isPinned) buf.writeln('Pinned: Yes');
    if (tags.isNotEmpty) buf.writeln('Tags: ${tags.join(', ')}');
    if (content.trim().isNotEmpty) buf.writeln('\n$content');
    buf.writeln('\nUpdated: ${AppFormatters.dateTime(updatedAt)}');
    return buf.toString().trim();
  }

  NoteItem copyWith({
    String? title,
    String? content,
    List<String>? tags,
    bool? isPinned,
  }) =>
      NoteItem(
        id: id,
        title: title ?? this.title,
        content: content ?? this.content,
        tags: tags ?? this.tags,
        isPinned: isPinned ?? this.isPinned,
        createdAt: createdAt,
        updatedAt: DateTime.now(),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'content': content,
        'tags': tags,
        'isPinned': isPinned,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory NoteItem.fromJson(Map<String, dynamic> j) => NoteItem(
        id: j['id'],
        title: j['title'] ?? 'Untitled Note',
        content: j['content'] ?? '',
        tags: List<String>.from(j['tags'] ?? []),
        isPinned: j['isPinned'] ?? false,
        createdAt: DateTime.tryParse(j['createdAt'] ?? '') ?? DateTime.now(),
        updatedAt: DateTime.tryParse(j['updatedAt'] ?? '') ?? DateTime.now(),
      );
}
