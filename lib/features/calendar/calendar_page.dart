import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:table_calendar/table_calendar.dart';

import '../home/tx_controller.dart';

class CalendarPage extends StatelessWidget {
  CalendarPage({super.key});

  final tx = Get.find<TxController>();
  final selectedDay = DateTime.now().obs;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('calendar'.tr)),
      body: Obx(() {
        final day = selectedDay.value;
        final list = tx.txList.where((t) =>
            t.date.year == day.year && t.date.month == day.month && t.date.day == day.day);
        return Column(
          children: [
            TableCalendar(
              firstDay: DateTime.utc(2020, 1, 1),
              lastDay: DateTime.utc(2035, 12, 31),
              focusedDay: day,
              selectedDayPredicate: (d) =>
                  d.year == day.year && d.month == day.month && d.day == day.day,
              onDaySelected: (sel, foc) => selectedDay.value = sel,
            ),
            Expanded(
              child: ListView(
                children: list
                    .map((e) => ListTile(
                          title: Text(e.description),
                          subtitle: Text(e.amount.toStringAsFixed(2)),
                        ))
                    .toList(),
              ),
            )
          ],
        );
      }),
    );
  }
}