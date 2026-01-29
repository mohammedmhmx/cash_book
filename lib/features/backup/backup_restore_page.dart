import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/backup_service.dart';
import '../home/tx_controller.dart';
import '../notebook/notebook_controller.dart';

class BackupRestorePage extends StatelessWidget {
  BackupRestorePage({super.key});

  final b = BackupService();

  @override
  Widget build(BuildContext context) {
    final tx = Get.find<TxController>();
    final notes = Get.find<NotebookController>();

    return Scaffold(
      appBar: AppBar(title: Text('backup_restore'.tr)),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            ListTile(
              leading: const Icon(Icons.backup),
              title: Text('backup'.tr),
              onTap: () async {
                final f = await b.backupToJson();
                await Share.shareXFiles([
                  XFile(f.path),
                ], text: 'Cash Book Backup');
              },
            ),
            ListTile(
              leading: const Icon(Icons.restore),
              title: Text('restore'.tr),
              onTap: () async {
                final ok = await b.restoreFromJsonPicker();
                if (!ok) return;
                await tx.load();
                await notes.load();
                Get.snackbar('Done', 'Restored successfully');
              },
            ),
          ],
        ),
      ),
    );
  }
}
