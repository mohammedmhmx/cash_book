import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:uuid/uuid.dart';

import '../../models/transaction_model.dart';
import '../home/tx_controller.dart';

class AddTransactionPage extends StatelessWidget {
  AddTransactionPage({super.key});

  final desc = TextEditingController();
  final amount = TextEditingController();
  final notes = TextEditingController();

  final type = TxType.received.obs;
  final date = DateTime.now().obs;
  final category = 'General'.obs;

  @override
  Widget build(BuildContext context) {
    final tx = Get.find<TxController>();

    return Scaffold(
      appBar: AppBar(title: Text('add_transaction'.tr)),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            TextField(controller: desc, decoration: InputDecoration(labelText: 'description'.tr)),
            const SizedBox(height: 12),
            TextField(
              controller: amount,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(labelText: 'amount'.tr),
            ),
            const SizedBox(height: 12),
            Obx(() => DropdownButtonFormField<TxType>(
                  value: type.value,
                  items: const [
                    DropdownMenuItem(value: TxType.received, child: Text('Received')),
                    DropdownMenuItem(value: TxType.paid, child: Text('Paid')),
                  ],
                  onChanged: (v) => type.value = v!,
                  decoration: InputDecoration(labelText: 'type'.tr),
                )),
            const SizedBox(height: 12),
            Obx(() => ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text('Date: ${date.value.toString().split(" ").first}'),
                  trailing: const Icon(Icons.date_range),
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      firstDate: DateTime(DateTime.now().year - 5),
                      lastDate: DateTime(DateTime.now().year + 1),
                      initialDate: date.value,
                    );
                    if (picked != null) date.value = picked;
                  },
                )),
            TextField(controller: notes, decoration: const InputDecoration(labelText: 'Notes')),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () async {
                  final a = double.tryParse(amount.text.trim()) ?? 0;
                  if (desc.text.trim().isEmpty || a <= 0) {
                    Get.snackbar('Error', 'Fill description and valid amount');
                    return;
                  }

                  final t = TransactionModel(
                    id: const Uuid().v4(),
                    description: desc.text.trim(),
                    amount: a,
                    type: type.value,
                    date: date.value,
                    category: category.value,
                    notes: notes.text.trim().isEmpty ? null : notes.text.trim(),
                  );

                  await tx.add(t);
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
}