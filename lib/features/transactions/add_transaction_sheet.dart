import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:uuid/uuid.dart';

import '../../models/transaction_model.dart';
import '../home/tx_controller.dart';

class AddTransactionSheet extends StatefulWidget {
  const AddTransactionSheet({super.key, this.prefilledType, this.editing});

  final TxType? prefilledType;
  final TransactionModel? editing;

  @override
  State<AddTransactionSheet> createState() => _AddTransactionSheetState();
}

class _AddTransactionSheetState extends State<AddTransactionSheet> {
  late final TextEditingController _desc;
  late final TextEditingController _amount;
  late final TextEditingController _notes;

  late TxType _type;
  late DateTime _date;
  late String _category;

  @override
  void initState() {
    super.initState();

    final e = widget.editing;
    _desc = TextEditingController(text: e?.description ?? '');
    _amount = TextEditingController(
      text: e == null ? '' : e.amount.toStringAsFixed(2),
    );
    _notes = TextEditingController(text: e?.notes ?? '');

    _type = e?.type ?? widget.prefilledType ?? TxType.received;
    _date = e?.date ?? DateTime.now();
    _category = e?.category ?? 'General';
  }

  @override
  void dispose() {
    _desc.dispose();
    _amount.dispose();
    _notes.dispose();
    super.dispose();
  }

  double _parseAmount(String s) {
    var x = s.trim();

    const ar = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
    for (var i = 0; i < ar.length; i++) {
      x = x.replaceAll(ar[i], '$i');
    }

    x = x.replaceAll('٫', '.').replaceAll(',', '.');
    x = x.replaceAll(' ', '');

    return double.tryParse(x) ?? 0;
  }

  @override
  Widget build(BuildContext context) {
    final tx = Get.find<TxController>();
    final isEdit = widget.editing != null;

    return AnimatedPadding(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOut,
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 12,
        bottom: 16 + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 44,
                height: 5,
                margin: const EdgeInsets.only(bottom: 10),
                decoration: BoxDecoration(
                  color: Theme.of(context).dividerColor.withOpacity(.5),
                  borderRadius: BorderRadius.circular(99),
                ),
              ),

              Row(
                children: [
                  Text(
                    isEdit ? 'Edit Transaction' : 'add_transaction'.tr,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () => Get.back(),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              TextField(
                controller: _desc,
                decoration: InputDecoration(labelText: 'description'.tr),
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: 10),

              TextField(
                controller: _amount,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(labelText: 'amount'.tr),
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: 10),

              DropdownButtonFormField<TxType>(
                value: _type,
                decoration: InputDecoration(labelText: 'type'.tr),
                items: [
                  DropdownMenuItem(
                    value: TxType.received,
                    child: Text('received'.tr),
                  ),
                  DropdownMenuItem(value: TxType.paid, child: Text('paid'.tr)),
                ],
                onChanged: (v) {
                  if (v == null) return;
                  setState(() => _type = v);
                },
              ),
              const SizedBox(height: 10),

              Card(
                child: ListTile(
                  title: Text(_date.toString().split(' ').first),
                  subtitle: Text('date'.tr),
                  trailing: const Icon(Icons.date_range),
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      firstDate: DateTime(DateTime.now().year - 5),
                      lastDate: DateTime(DateTime.now().year + 1),
                      initialDate: _date,
                    );
                    if (picked != null) setState(() => _date = picked);
                  },
                ),
              ),

              const SizedBox(height: 10),
              TextField(
                controller: _notes,
                decoration: InputDecoration(labelText: 'notes'.tr),
                maxLines: 3,
                textInputAction: TextInputAction.newline,
              ),

              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () async {
                    final desc = _desc.text.trim();
                    final amount = _parseAmount(_amount.text);

                    if (desc.isEmpty) {
                      Get.snackbar('Error', 'Please enter description');
                      return;
                    }
                    if (amount <= 0) {
                      Get.snackbar('Error', 'Please enter valid amount');
                      return;
                    }

                    final t = TransactionModel(
                      id: isEdit ? widget.editing!.id : const Uuid().v4(),
                      description: desc,
                      amount: amount,
                      type: _type,
                      date: _date,
                      category: _category,
                      notes: _notes.text.trim().isEmpty
                          ? null
                          : _notes.text.trim(),
                    );

                    try {
                      if (isEdit) {
                        await tx.updateTx(t);
                      } else {
                        await tx.add(t);
                      }
                      Get.back();
                    } catch (e) {
                      Get.snackbar('Error', e.toString());
                    }
                  },
                  child: Text(isEdit ? 'Update' : 'save'.tr),
                ),
              ),

              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }
}
