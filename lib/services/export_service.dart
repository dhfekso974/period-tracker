import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

import '../models/app_settings.dart';
import '../models/cycle_entry.dart';

class ExportService {
  static Future<String> exportJson(
    List<CycleEntry> entries,
    AppSettings settings,
  ) async {
    final dir = await getApplicationDocumentsDirectory();
    final stamp = DateTime.now()
        .toIso8601String()
        .replaceAll(':', '-')
        .replaceAll('.', '-');
    final file = File('${dir.path}/period_backup_$stamp.json');
    final payload = {
      'app': 'period_tracker',
      'version': 1,
      'exportedAt': DateTime.now().toIso8601String(),
      'settings': settings.toJson(),
      'entries': entries.map((e) => e.toJson()).toList(),
    };
    await file.writeAsString(jsonEncode(payload));
    return file.path;
  }
}
