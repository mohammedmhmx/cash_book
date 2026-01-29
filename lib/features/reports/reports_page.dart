import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../home/tx_controller.dart';
import '../../models/transaction_model.dart';

enum ReportMode { daily, monthly, yearly }

class ReportsPage extends StatelessWidget {
  ReportsPage({super.key});

  final tx = Get.find<TxController>();

  final mode = ReportMode.daily.obs;
  final selected = DateTime.now().obs;

  @override
  Widget build(BuildContext context) {
    final nf = NumberFormat('#,##0.00');

    return Scaffold(
      appBar: AppBar(title: Text('reports'.tr)),
      body: Obx(() {
        final m = mode.value;
        final s = selected.value;

        final filtered = _filterByMode(tx.txList, m, s);
        final sorted = [...filtered]..sort((a, b) => b.date.compareTo(a.date));

        final receivedTotal = sorted
            .where((e) => e.type == TxType.received)
            .fold(0.0, (a, b) => a + b.amount);

        final paidTotal = sorted
            .where((e) => e.type == TxType.paid)
            .fold(0.0, (a, b) => a + b.amount);

        final balance = receivedTotal - paidTotal;

        return ListView(
          padding: const EdgeInsets.all(12),
          children: [
            _modeSelector(),
            const SizedBox(height: 12),
            _datePicker(context),
            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(child: _stat(context, 'received'.tr, nf.format(receivedTotal), Colors.green)),
                const SizedBox(width: 10),
                Expanded(child: _stat(context, 'paid'.tr, nf.format(paidTotal), Colors.red)),
                const SizedBox(width: 10),
                Expanded(
                  child: _stat(
                    context,
                    'balance'.tr,
                    nf.format(balance),
                    balance >= 0 ? Colors.green : Colors.red,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),
            Text('${'transactions'.tr} (${sorted.length})',
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),

            if (sorted.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 24),
                child: Center(child: Text('no_data_period'.tr)),
              )
            else
              ...sorted.map((t) => _txLine(context, t, nf)),
          ],
        );
      }),
    );
  }

  Widget _modeSelector() {
    Widget chip(String text, ReportMode v) => Obx(
          () => ChoiceChip(
            label: Text(text),
            selected: mode.value == v,
            onSelected: (_) => mode.value = v,
          ),
        );

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          chip('daily'.tr, ReportMode.daily),
          const SizedBox(width: 8),
          chip('monthly'.tr, ReportMode.monthly),
          const SizedBox(width: 8),
          chip('yearly'.tr, ReportMode.yearly),
        ],
      ),
    );
  }

  Widget _datePicker(BuildContext context) {
    return Obx(() {
      final m = mode.value;
      final s = selected.value;

      String label;
      if (m == ReportMode.daily) {
        label = DateFormat('yyyy-MM-dd').format(s);
      } else if (m == ReportMode.monthly) {
        label = DateFormat('yyyy-MM').format(s);
      } else {
        label = DateFormat('yyyy').format(s);
      }

      return Card(
        child: ListTile(
          title: Text(label),
          subtitle: Text('select_period'.tr),
          trailing: const Icon(Icons.date_range),
          onTap: () async {
            if (m == ReportMode.daily) {
              final d = await showDatePicker(
                context: context,
                firstDate: DateTime(DateTime.now().year - 5),
                lastDate: DateTime(DateTime.now().year + 1),
                initialDate: s,
              );
              if (d != null) selected.value = d;
            } else if (m == ReportMode.monthly) {
              final d = await showDatePicker(
                context: context,
                firstDate: DateTime(DateTime.now().year - 5),
                lastDate: DateTime(DateTime.now().year + 1),
                initialDate: s,
              );
              if (d != null) selected.value = DateTime(d.year, d.month, 1);
            } else {
              final d = await showDatePicker(
                context: context,
                firstDate: DateTime(DateTime.now().year - 5),
                lastDate: DateTime(DateTime.now().year + 1),
                initialDate: s,
              );
              if (d != null) selected.value = DateTime(d.year, 1, 1);
            }
          },
        ),
      );
    });
  }

  Widget _stat(BuildContext context, String title, String value, Color color) {
    final cs = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 6),
            Text(value, style: TextStyle(fontWeight: FontWeight.w900, color: color)),
            const SizedBox(height: 6),
            Container(
              height: 4,
              width: double.infinity,
              decoration: BoxDecoration(
                color: cs.surfaceContainerHighest.withOpacity(.55),
                borderRadius: BorderRadius.circular(99),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _txLine(BuildContext context, TransactionModel t, NumberFormat nf) {
    final isRec = t.type == TxType.received;
    final color = isRec ? Colors.green : Colors.red;
    final dateStr = DateFormat('yyyy-MM-dd').format(t.date);

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Card(
        child: ListTile(
          leading: CircleAvatar(
            backgroundColor: color.withOpacity(.12),
            child: Icon(isRec ? Icons.arrow_downward : Icons.arrow_upward, color: color),
          ),
          title: Text(t.description, maxLines: 1, overflow: TextOverflow.ellipsis),
          subtitle: Text(dateStr),
          trailing: Text(
            nf.format(t.amount),
            style: TextStyle(color: color, fontWeight: FontWeight.w900),
          ),
        ),
      ),
    );
  }

  List<TransactionModel> _filterByMode(List<TransactionModel> all, ReportMode m, DateTime s) {
    bool sameDay(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;
    bool sameMonth(DateTime a, DateTime b) => a.year == b.year && a.month == b.month;
    bool sameYear(DateTime a, DateTime b) => a.year == b.year;

    if (m == ReportMode.daily) {
      return all.where((t) => sameDay(t.date, s)).toList();
    } else if (m == ReportMode.monthly) {
      return all.where((t) => sameMonth(t.date, s)).toList();
    } else {
      return all.where((t) => sameYear(t.date, s)).toList();
    }
  }
}