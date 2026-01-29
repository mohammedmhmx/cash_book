import 'package:get/get.dart';
import 'package:uuid/uuid.dart';

import '../../models/note_model.dart';

class NotebookController extends GetxController {
  final notes = <NoteModel>[].obs;

  /// ✅ موجودة لتوافق صفحات مثل Backup/Restore
  Future<void> load() async {
    // إذا لاحقاً ستربط SQLite: حمّل هنا من قاعدة البيانات
    // حالياً: لا شيء لأننا نخزن بالذاكرة/أو ستضيف حفظ لاحقاً
    return;
  }

  void addNote(String content) {
    final text = content.trim();
    if (text.isEmpty) return;

    notes.insert(
      0,
      NoteModel(
        id: const Uuid().v4(),
        content: text,
        date: DateTime.now(),
      ),
    );
  }

  void editNote(NoteModel oldNote, String newContent) {
    final text = newContent.trim();
    if (text.isEmpty) return;

    final i = notes.indexWhere((n) => n.id == oldNote.id);
    if (i != -1) {
      notes[i] = NoteModel(
        id: oldNote.id,
        content: text,
        date: DateTime.now(),
      );
    }
  }

  void deleteNote(String id) {
    notes.removeWhere((n) => n.id == id);
  }
}