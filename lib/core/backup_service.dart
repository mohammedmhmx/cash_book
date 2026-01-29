import 'dart:convert';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';

import '../core/db_helper.dart';

class BackupService {
  final db = DBHelper.i;

  Future<File> backupToJson() async {
    final d = await db.db;
    final tx = await d.query('transactions');
    final notes = await d.query('notes');

    final jsonStr = jsonEncode({'transactions': tx, 'notes': notes});
    final dir = await getApplicationDocumentsDirectory();
    final f = File('${dir.path}/cash_book_backup.json');
    await f.writeAsString(jsonStr);
    return f;
  }

  Future<bool> restoreFromJsonPicker() async {
    final pick = await FilePicker.platform.pickFiles(type: FileType.custom, allowedExtensions: ['json']);
    if (pick == null || pick.files.single.path == null) return false;

    final f = File(pick.files.single.path!);
    final obj = jsonDecode(await f.readAsString()) as Map<String, dynamic>;

    final d = await db.db;
    final batch = d.batch();

    batch.delete('transactions');
    batch.delete('notes');

    for (final m in (obj['transactions'] as List)) {
      batch.insert('transactions', Map<String, Object?>.from(m));
    }
    for (final m in (obj['notes'] as List)) {
      batch.insert('notes', Map<String, Object?>.from(m));
    }

    await batch.commit(noResult: true);
    return true;
  }
}