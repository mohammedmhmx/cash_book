import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import 'notebook_controller.dart';
import '../../models/note_model.dart';

class NotebookPage extends StatelessWidget {
  NotebookPage({super.key});

  final c = Get.find<NotebookController>();
  final _query = ''.obs;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('notebook'.tr)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openSheet(context),
        icon: const Icon(Icons.add),
        label: Text('add'.tr),
      ),
      body: Obx(() {
        final q = _query.value.toLowerCase();
        final list = q.isEmpty
            ? c.notes
            : c.notes
                  .where((n) => n.content.toLowerCase().contains(q))
                  .toList();

        return ListView(
          padding: const EdgeInsets.all(12),
          children: [
            _searchBar(),
            const SizedBox(height: 12),

            if (list.isEmpty)
              _emptyState()
            else
              ...list.map((n) => _noteCard(context, n)),
            const SizedBox(height: 90),
          ],
        );
      }),
    );
  }

  // ===== UI =====

  Widget _searchBar() {
    return TextField(
      decoration: InputDecoration(
        hintText: 'search'.tr,
        prefixIcon: const Icon(Icons.search),
      ),
      onChanged: (v) => _query.value = v,
    );
  }

  Widget _noteCard(BuildContext context, NoteModel n) {
    final date = DateFormat('yyyy-MM-dd  HH:mm').format(n.date);

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Card(
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => _openSheet(context, editing: n),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  n.content,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Text(date, style: Theme.of(context).textTheme.bodySmall),
                    const Spacer(),
                    IconButton(
                      onPressed: () => _confirmDelete(n.id),
                      icon: const Icon(Icons.delete_outline),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _emptyState() {
    return Padding(
      padding: const EdgeInsets.only(top: 60),
      child: Column(
        children: [
          Icon(Icons.note_alt_outlined, size: 64, color: Colors.grey),
          const SizedBox(height: 12),
          Text('no_notes'.tr, style: const TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }

  

  void _openSheet(BuildContext context, {NoteModel? editing}) {
    final ctrl = TextEditingController(text: editing?.content ?? '');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => Padding(
        padding: EdgeInsets.only(
          left: 16,
          right: 16,
          top: 16,
          bottom: 16 + MediaQuery.of(context).viewInsets.bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              editing == null ? 'add_note'.tr : 'edit_note'.tr,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: ctrl,
              maxLines: 6,
              decoration: InputDecoration(hintText: 'note_content'.tr),
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () {
                  final text = ctrl.text.trim();
                  if (text.isEmpty) return;

                  if (editing == null) {
                    c.addNote(text);
                  } else {
                    c.addNote(ctrl.text);
                    c.editNote(editing, ctrl.text);
                  }
                  Get.back();
                },
                child: Text('save'.tr),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmDelete(String id) {
    Get.defaultDialog(
      title: 'delete'.tr,
      middleText: 'confirm_delete'.tr,
      textCancel: 'cancel'.tr,
      textConfirm: 'delete'.tr,
      onConfirm: () {
        c.deleteNote(id);
        Get.back();
      },
    );
  }
}
