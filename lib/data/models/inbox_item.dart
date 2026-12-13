import 'package:uuid/uuid.dart';
import '../../core/utils/formatters.dart';

/// Rapid-capture Inbox / Quickies item for unfiltered thoughts or saved links
/// (websites, Instagram reels/posts, YouTube videos, articles, etc.).
class InboxItem {
  final String id;
  String content;
  String? url;
  String? label;
  bool isArchived;
  DateTime createdAt;

  InboxItem({
    String? id,
    required this.content,
    String? url,
    this.label,
    this.isArchived = false,
    DateTime? createdAt,
  })  : id = id ?? const Uuid().v4(),
        url = url ?? AppFormatters.extractFirstUrl(content),
        createdAt = createdAt ?? DateTime.now();

  bool get hasLink => url != null && url!.trim().isNotEmpty;

  String get displayLabel {
    if (label != null && label!.trim().isNotEmpty) return label!.trim();
    if (hasLink) return AppFormatters.urlHostLabel(url!);
    return 'Quickie';
  }

  String toTxt() {
    final buf = StringBuffer();
    buf.writeln('INBOX ITEM ($displayLabel)');
    buf.writeln(content);
    if (hasLink && !content.contains(url!)) {
      buf.writeln('Link: $url');
    }
    buf.writeln('\nSaved: ${AppFormatters.dateTime(createdAt)}');
    return buf.toString().trim();
  }

  InboxItem copyWith({
    String? content,
    Object? url = _sentinel,
    Object? label = _sentinel,
    bool? isArchived,
  }) =>
      InboxItem(
        id: id,
        content: content ?? this.content,
        url: url == _sentinel ? this.url : url as String?,
        label: label == _sentinel ? this.label : label as String?,
        isArchived: isArchived ?? this.isArchived,
        createdAt: createdAt,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'content': content,
        'url': url,
        'label': label,
        'isArchived': isArchived,
        'createdAt': createdAt.toIso8601String(),
      };

  factory InboxItem.fromJson(Map<String, dynamic> j) => InboxItem(
        id: j['id'],
        content: j['content'] ?? '',
        url: j['url'],
        label: j['label'],
        isArchived: j['isArchived'] ?? false,
        createdAt: DateTime.tryParse(j['createdAt'] ?? '') ?? DateTime.now(),
      );
}

const Object _sentinel = Object();
