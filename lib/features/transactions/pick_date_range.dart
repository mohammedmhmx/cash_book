import 'package:flutter/material.dart';
import '../home/tx_controller.dart';

Future<void> pickDateRange(BuildContext context, TxController c) async {
  final now = DateTime.now();
  final r = await showDateRangePicker(
    context: context,
    firstDate: DateTime(now.year - 5),
    lastDate: DateTime(now.year + 1),
    initialDateRange: c.dateRange.value,
  );

  if (r != null) {
    c.dateRange.value = r;
    c.typeFilter.value = TypeFilter.date;
  }
}