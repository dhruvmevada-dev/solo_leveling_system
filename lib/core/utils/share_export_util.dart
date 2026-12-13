import 'dart:convert';
import 'dart:io';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../theme/app_theme.dart';

class ShareExportUtil {
  static const JsonEncoder _prettyEncoder = JsonEncoder.withIndent('  ');

  /// Copy any object's JSON representation to the clipboard.
  static Future<void> copyAsJson(
    BuildContext context, {
    required String type,
    required Map<String, dynamic> jsonMap,
  }) async {
    final payload = {
      'type': type,
      'exportedAt': DateTime.now().toIso8601String(),
      'data': jsonMap,
    };
    final pretty = _prettyEncoder.convert(payload);
    await Clipboard.setData(ClipboardData(text: pretty));

    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle_outline,
                color: AppColors.success, size: 18),
            const SizedBox(width: 8),
            Text('Copied $type as JSON'),
          ],
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  /// Create a clean .txt file for an item and open the system share sheet.
  static Future<void> shareAsTxtFile(
    BuildContext context, {
    required String fileNamePrefix,
    required String title,
    required String content,
  }) async {
    try {
      final dir = await getTemporaryDirectory();
      final safeName = _sanitizeFileName(fileNamePrefix);
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final file = File('${dir.path}/${safeName}_$timestamp.txt');
      await file.writeAsString(content, flush: true);

      await Share.shareXFiles(
        [XFile(file.path, mimeType: 'text/plain')],
        subject: title,
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not share file: $e'),
        ),
      );
    }
  }

  /// Share a raw CSV file (for full backup export).
  static Future<void> shareFile(
    BuildContext context, {
    required File file,
    required String subject,
    String mimeType = 'text/csv',
  }) async {
    try {
      await Share.shareXFiles(
        [XFile(file.path, mimeType: mimeType)],
        subject: subject,
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Export failed: $e')),
      );
    }
  }

  static String _sanitizeFileName(String raw) {
    final cleaned = raw
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
        .replaceAll(RegExp(r'^_+|_+$'), '');
    if (cleaned.isEmpty) return 'solo_system_item';
    return cleaned.length > 36 ? cleaned.substring(0, 36) : cleaned;
  }
}
