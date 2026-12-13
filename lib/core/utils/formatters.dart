import 'package:intl/intl.dart';

class AppFormatters {
  static String shortDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final d = DateTime(date.year, date.month, date.day);
    final diff = d.difference(today).inDays;

    if (diff == 0) return 'Today';
    if (diff == 1) return 'Tomorrow';
    if (diff == -1) return 'Yesterday';
    return DateFormat('MMM d').format(date);
  }

  static String dateTime(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final d = DateTime(date.year, date.month, date.day);
    final time = DateFormat('h:mm a').format(date);

    if (d == today) return 'Today, $time';
    if (d == today.add(const Duration(days: 1))) return 'Tomorrow, $time';
    return DateFormat('MMM d, h:mm a').format(date);
  }

  static String relativeTime(DateTime date) {
    final diff = DateTime.now().difference(date);
    if (diff.inSeconds < 60) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return DateFormat('MMM d').format(date);
  }

  static String countdown(DateTime deadline) {
    final diff = deadline.difference(DateTime.now());
    if (diff.isNegative) return 'Overdue';
    if (diff.inDays >= 1) return '${diff.inDays}d ${diff.inHours % 24}h left';
    if (diff.inHours >= 1) return '${diff.inHours}h ${diff.inMinutes % 60}m left';
    return '${diff.inMinutes.clamp(1, 59)}m left';
  }

  static final RegExp _urlRegex = RegExp(
    r'(https?:\/\/[^\s]+)|(www\.[^\s]+)',
    caseSensitive: false,
  );

  static String? extractFirstUrl(String text) {
    final match = _urlRegex.firstMatch(text);
    if (match == null) return null;
    final raw = match.group(0)!;
    return raw.startsWith('http') ? raw : 'https://$raw';
  }

  static String urlHostLabel(String url) {
    try {
      final uri = Uri.parse(url);
      final host = uri.host.replaceFirst(RegExp(r'^www\.'), '');
      if (host.contains('instagram')) return 'Instagram';
      if (host.contains('youtube') || host.contains('youtu.be')) return 'YouTube';
      if (host.contains('x.com') || host.contains('twitter')) return 'X / Twitter';
      if (host.contains('github')) return 'GitHub';
      if (host.contains('reddit')) return 'Reddit';
      return host;
    } catch (_) {
      return 'Link';
    }
  }
}
