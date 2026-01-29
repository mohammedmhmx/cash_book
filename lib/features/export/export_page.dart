import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/export_service.dart';
import '../home/tx_controller.dart';

class ExportPage extends StatelessWidget {
  ExportPage({super.key});

  final tx = Get.find<TxController>();
  final s = ExportService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('export'.tr)),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            ListTile(
              leading: const Icon(Icons.picture_as_pdf),
              title: const Text('Export PDF'),
              onTap: () async {
                final f = await s.exportPdf(tx.filtered);
                await Share.shareXFiles([XFile(f.path)], text: 'Cash Book PDF');
              },
            ),
            ListTile(
              leading: const Icon(Icons.table_chart),
              title: const Text('Export Excel'),
              onTap: () async {
                final f = await s.exportExcel(tx.filtered);
                await Share.shareXFiles([XFile(f.path)], text: 'Cash Book Excel');
              },
            ),
            ListTile(
              leading: const Icon(Icons.print),
              title: Text('print'.tr),
              onTap: () async {
                final f = await s.exportPdf(tx.filtered);
                await s.printPdf(f);
              },
            ),
          ],
        ),
      ),
    );
  }
}